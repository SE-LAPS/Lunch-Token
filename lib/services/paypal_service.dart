import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

class PayPalService {
  // PayPal Sandbox Configuration
  static const String _clientId = 'AeHPs6dTrnJQ4-zxgZp_H2FqZpd_DDp-MlyDv-tFddwlOgEIF3k6fnl6UuJTqoF9o6FGaP2qbML9t5ay';
  static const String _clientSecret = 'EHRRBB3L1rnF6DOG9qmL9uRL36lV8wA6Kjv0GQwgXz5pUF4aTf_13qOsGbM-37wYNzdOnf16IgQYCsRF';
  static const String _sandboxUrl = 'https://api.sandbox.paypal.com';
  static const String _returnUrl = 'https://lunchtoken.app/success'; // Update with your domain
  static const String _cancelUrl = 'https://lunchtoken.app/cancel';   // Update with your domain
  
  // Sandbox email for testing
  static const String developerEmail = 'isuruudantha2000@gmail.com';
  
  // Token price configuration
  static const double tokenPrice = 5.00; // $5 per token
  static const String currency = 'USD';

  /// Launch real PayPal payment - Web and Mobile compatible
  static Future<bool> launchPayPalPayment({
    required BuildContext context,
    required int tokenCount,
    required Function(Map<String, dynamic>) onPaymentSuccess,
    required Function(String) onPaymentError,
    required Function() onPaymentCancel,
  }) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Create PayPal order
      final orderResponse = await createPaymentOrder(tokenCount: tokenCount);
      
      // Hide loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (orderResponse == null) {
        onPaymentError('Failed to create PayPal order. Please check your credentials.');
        return false;
      }

      final approvalUrl = getApprovalUrl(orderResponse);
      if (approvalUrl == null) {
        onPaymentError('Failed to get PayPal approval URL');
        return false;
      }

      if (kIsWeb) {
        // Web platform - redirect to PayPal
        return await _handleWebPayment(
          context: context,
          approvalUrl: approvalUrl,
          orderId: orderResponse['id'],
          tokenCount: tokenCount,
          onPaymentSuccess: onPaymentSuccess,
          onPaymentError: onPaymentError,
          onPaymentCancel: onPaymentCancel,
        );
      } else {
        // Mobile platform - use in-app browser
        return await _handleMobilePayment(
          context: context,
          approvalUrl: approvalUrl,
          orderId: orderResponse['id'],
          tokenCount: tokenCount,
          onPaymentSuccess: onPaymentSuccess,
          onPaymentError: onPaymentError,
          onPaymentCancel: onPaymentCancel,
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Hide loading dialog
      }
      onPaymentError('Payment error: ${e.toString()}');
      return false;
    }
  }

  /// Handle web platform payment with real PayPal redirect
  static Future<bool> _handleWebPayment({
    required BuildContext context,
    required String approvalUrl,
    required String orderId,
    required int tokenCount,
    required Function(Map<String, dynamic>) onPaymentSuccess,
    required Function(String) onPaymentError,
    required Function() onPaymentCancel,
  }) async {
    try {
      // Show PayPal redirect dialog
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => PayPalRedirectDialog(
          approvalUrl: approvalUrl,
          orderId: orderId,
          tokenCount: tokenCount,
          onPaymentSuccess: onPaymentSuccess,
          onPaymentError: onPaymentError,
          onPaymentCancel: onPaymentCancel,
        ),
      );

      return result == true;
    } catch (e) {
      onPaymentError('Web payment error: ${e.toString()}');
      return false;
    }
  }

  /// Handle mobile platform payment
  static Future<bool> _handleMobilePayment({
    required BuildContext context,
    required String approvalUrl,
    required String orderId,
    required int tokenCount,
    required Function(Map<String, dynamic>) onPaymentSuccess,
    required Function(String) onPaymentError,
    required Function() onPaymentCancel,
  }) async {
    try {
      // For mobile, redirect to PayPal in external browser
      final uri = Uri.parse(approvalUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        
        // Show completion dialog for mobile users
        final result = await showDialog<bool>(
          context: context,
          builder: (context) => MobilePaymentCompletionDialog(
            orderId: orderId,
            tokenCount: tokenCount,
            onPaymentSuccess: onPaymentSuccess,
            onPaymentError: onPaymentError,
            onPaymentCancel: onPaymentCancel,
          ),
        );
        
        return result == true;
      } else {
        onPaymentError('Could not launch PayPal URL');
        return false;
      }
    } catch (e) {
      onPaymentError('Mobile payment error: ${e.toString()}');
      return false;
    }
  }

  /// Create real PayPal payment order
  static Future<Map<String, dynamic>?> createPaymentOrder({
    required int tokenCount,
  }) async {
    try {
      final totalAmount = (tokenPrice * tokenCount).toStringAsFixed(2);
      final accessToken = await _getAccessToken();
      
      if (accessToken == null) {
        debugPrint('Failed to get PayPal access token');
        return null;
      }

      final orderData = {
        'intent': 'CAPTURE',
        'purchase_units': [
          {
            'reference_id': 'LUNCH_TOKEN_${DateTime.now().millisecondsSinceEpoch}',
            'amount': {
              'currency_code': currency,
              'value': totalAmount,
              'breakdown': {
                'item_total': {
                  'currency_code': currency,
                  'value': totalAmount,
                }
              }
            },
            'items': [
              {
                'name': tokenCount == 1 ? 'Lunch Token' : 'Lunch Tokens',
                'description': 'Digital lunch token${tokenCount > 1 ? 's' : ''} for canteen purchases',
                'quantity': tokenCount.toString(),
                'unit_amount': {
                  'currency_code': currency,
                  'value': tokenPrice.toStringAsFixed(2),
                }
              }
            ],
            'payee': {
              'email_address': developerEmail,
            }
          }
        ],
        'application_context': {
          'return_url': _returnUrl,
          'cancel_url': _cancelUrl,
          'brand_name': 'Lunch Token App',
          'user_action': 'PAY_NOW',
          'payment_method': {
            'payee_preferred': 'UNRESTRICTED'
          }
        }
      };

      final response = await http.post(
        Uri.parse('$_sandboxUrl/v2/checkout/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'PayPal-Request-Id': 'LUNCH_TOKEN_${DateTime.now().millisecondsSinceEpoch}',
        },
        body: json.encode(orderData),
      );

      debugPrint('PayPal Order Creation Response: ${response.statusCode}');
      debugPrint('PayPal Order Creation Body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        return {
          'id': responseData['id'],
          'status': responseData['status'],
          'links': responseData['links'],
          'amount': totalAmount,
          'tokenCount': tokenCount,
        };
      } else {
        debugPrint('PayPal order creation failed: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('PayPal Service Error: $e');
      return null;
    }
  }

  /// Get PayPal approval URL from order response
  static String? getApprovalUrl(Map<String, dynamic> orderResponse) {
    try {
      final links = orderResponse['links'] as List<dynamic>;
      for (final link in links) {
        if (link['rel'] == 'approve') {
          return link['href'];
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error getting approval URL: $e');
      return null;
    }
  }

  /// Capture PayPal payment after approval
  static Future<Map<String, dynamic>?> capturePayment(String orderId) async {
    try {
      final accessToken = await _getAccessToken();
      if (accessToken == null) return null;

      final response = await http.post(
        Uri.parse('$_sandboxUrl/v2/checkout/orders/$orderId/capture'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'PayPal-Request-Id': 'CAPTURE_${DateTime.now().millisecondsSinceEpoch}',
        },
      );

      debugPrint('PayPal Capture Response: ${response.statusCode}');
      debugPrint('PayPal Capture Body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        return {
          'id': responseData['id'],
          'status': responseData['status'],
          'payer': responseData['payer'],
          'purchase_units': responseData['purchase_units'],
        };
      } else {
        debugPrint('PayPal capture failed: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Payment capture error: $e');
      return null;
    }
  }

  /// Get access token from PayPal
  static Future<String?> _getAccessToken() async {
    try {
      final credentials = base64Encode(utf8.encode('$_clientId:$_clientSecret'));
      
      final response = await http.post(
        Uri.parse('$_sandboxUrl/v1/oauth2/token'),
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'grant_type=client_credentials',
      );

      debugPrint('PayPal Token Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['access_token'];
      } else {
        debugPrint('PayPal token error: ${response.body}');
      }
      return null;
    } catch (e) {
      debugPrint('Access token error: $e');
      return null;
    }
  }

  /// Format payment success message
  static String formatPaymentSuccessMessage(Map<String, dynamic> result) {
    final paymentId = result['paymentId'] ?? result['id'] ?? 'Unknown';
    final amount = result['amount'] ?? 'Unknown';
    final tokenCount = result['tokenCount'] ?? 1;
    
    return 'Payment successful!\n'
           'Payment ID: $paymentId\n'
           'Amount: \$$amount USD\n'
           'Tokens: $tokenCount';
  }

  /// Create test payment data for development
  static Map<String, dynamic> createTestPaymentData(int tokenCount) {
    final totalAmount = (tokenPrice * tokenCount).toStringAsFixed(2);
    final random = Random();
    
    return {
      'success': true,
      'paymentId': 'PAY_${random.nextInt(999999).toString().padLeft(6, '0')}',
      'orderId': 'ORDER_${random.nextInt(999999).toString().padLeft(6, '0')}',
      'amount': totalAmount,
      'tokenCount': tokenCount,
      'currency': currency,
      'status': 'COMPLETED',
      'timestamp': DateTime.now().toIso8601String(),
      'payer': {
        'email': developerEmail,
        'name': 'Test User',
      }
    };
  }
}

/// PayPal Redirect Dialog for Web
class PayPalRedirectDialog extends StatefulWidget {
  final String approvalUrl;
  final String orderId;
  final int tokenCount;
  final Function(Map<String, dynamic>) onPaymentSuccess;
  final Function(String) onPaymentError;
  final Function() onPaymentCancel;

  const PayPalRedirectDialog({
    Key? key,
    required this.approvalUrl,
    required this.orderId,
    required this.tokenCount,
    required this.onPaymentSuccess,
    required this.onPaymentError,
    required this.onPaymentCancel,
  }) : super(key: key);

  @override
  State<PayPalRedirectDialog> createState() => _PayPalRedirectDialogState();
}

class _PayPalRedirectDialogState extends State<PayPalRedirectDialog> {
  bool _isProcessing = false;

  void _redirectToPayPal() async {
    try {
      final uri = Uri.parse(widget.approvalUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        // Keep dialog open for user to confirm completion
      } else {
        widget.onPaymentError('Could not launch PayPal URL');
        Navigator.of(context).pop(false);
      }
    } catch (e) {
      widget.onPaymentError('Error launching PayPal: ${e.toString()}');
      Navigator.of(context).pop(false);
    }
  }

  void _checkPaymentCompletion() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // Capture the payment
      final captureResult = await PayPalService.capturePayment(widget.orderId);
      
      if (captureResult != null && captureResult['status'] == 'COMPLETED') {
        // Payment successful
        final successData = {
          'success': true,
          'paymentId': captureResult['id'],
          'orderId': widget.orderId,
          'amount': (PayPalService.tokenPrice * widget.tokenCount).toStringAsFixed(2),
          'tokenCount': widget.tokenCount,
          'captureData': captureResult,
        };
        
        widget.onPaymentSuccess(successData);
        Navigator.of(context).pop(true);
      } else {
        widget.onPaymentError('Payment not completed yet or failed. Please try again.');
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      widget.onPaymentError('Error checking payment: ${e.toString()}');
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.payment, color: Color(0xFF0070BA)), // PayPal blue
          SizedBox(width: 12),
          Text('PayPal Payment'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Payment Summary:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Items: ${widget.tokenCount} Token${widget.tokenCount > 1 ? 's' : ''}'),
          Text('Total: \$${(PayPalService.tokenPrice * widget.tokenCount).toStringAsFixed(2)} USD'),

          if (_isProcessing) ...[
            const SizedBox(height: 16),
            const Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Checking payment status...'),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isProcessing ? null : () {
            widget.onPaymentCancel();
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        if (!_isProcessing) ...[
          ElevatedButton(
            onPressed: _redirectToPayPal,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0070BA),
              foregroundColor: Colors.white,
            ),
            child: const Text('Open PayPal'),
          ),
          const SizedBox(width: 8),
        ],
        ElevatedButton(
          onPressed: _isProcessing ? null : _checkPaymentCompletion,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: _isProcessing 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text('Check Payment'),
        ),
      ],
    );
  }
}

/// Mobile Payment Completion Dialog
class MobilePaymentCompletionDialog extends StatefulWidget {
  final String orderId;
  final int tokenCount;
  final Function(Map<String, dynamic>) onPaymentSuccess;
  final Function(String) onPaymentError;
  final Function() onPaymentCancel;

  const MobilePaymentCompletionDialog({
    Key? key,
    required this.orderId,
    required this.tokenCount,
    required this.onPaymentSuccess,
    required this.onPaymentError,
    required this.onPaymentCancel,
  }) : super(key: key);

  @override
  State<MobilePaymentCompletionDialog> createState() => _MobilePaymentCompletionDialogState();
}

class _MobilePaymentCompletionDialogState extends State<MobilePaymentCompletionDialog> {
  bool _isProcessing = false;

  void _checkPaymentCompletion() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final captureResult = await PayPalService.capturePayment(widget.orderId);
      
      if (captureResult != null && captureResult['status'] == 'COMPLETED') {
        final successData = {
          'success': true,
          'paymentId': captureResult['id'],
          'orderId': widget.orderId,
          'amount': (PayPalService.tokenPrice * widget.tokenCount).toStringAsFixed(2),
          'tokenCount': widget.tokenCount,
          'captureData': captureResult,
        };
        
        widget.onPaymentSuccess(successData);
        Navigator.of(context).pop(true);
      } else {
        widget.onPaymentError('Payment not completed yet. Please try again.');
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      widget.onPaymentError('Error checking payment: ${e.toString()}');
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Complete Payment'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.payment, size: 48, color: Color(0xFF0070BA)),
          const SizedBox(height: 16),
          const Text(
            'Please complete your payment in the PayPal app or browser, then click "Check Payment" below.',
            textAlign: TextAlign.center,
          ),
          if (_isProcessing) ...[
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 8),
            const Text('Checking payment status...'),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isProcessing ? null : () {
            widget.onPaymentCancel();
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isProcessing ? null : _checkPaymentCompletion,
          child: const Text('Check Payment'),
        ),
      ],
    );
  }
} 