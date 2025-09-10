import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/token_model.dart';
import '../services/token_service.dart';
import '../utils/constants.dart';
import '../widgets/qrcode_widget.dart';

class TokenDetailScreen extends StatelessWidget {
  final TokenModel token;

  const TokenDetailScreen({Key? key, required this.token}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // QR Code Section
            Container(
              width: double.infinity,
              color: AppColors.surface,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  QRCodeWidget(data: token.tokenNumber),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.lunchToken,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Valid until ${DateFormat('h:mm a').format(token.validUntil)} today',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (token.status == TokenStatus.active) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'QR code refreshes in 18 seconds',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Token Details
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Token Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _DetailRow(
                    label: 'Token ID',
                    value: token.tokenNumber,
                  ),
                  _DetailRow(
                    label: 'Purchase Date',
                    value: DateFormat('MMM d, y').format(token.purchaseDate),
                  ),
                  _DetailRow(
                    label: 'Valid Until',
                    value: DateFormat('MMM d, y (h:mm a)').format(token.validUntil),
                  ),
                  _DetailRow(
                    label: 'Status',
                    value: _getStatusText(token.status),
                    valueColor: _getStatusColor(token.status),
                  ),
                  if (token.usedAt != null)
                    _DetailRow(
                      label: 'Used At',
                      value: DateFormat('MMM d, y (h:mm a)').format(token.usedAt!),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Action Button
            if (token.status == TokenStatus.active && !token.isExpired)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _useToken(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    child: const Text('Mark as Used'),
                  ),
                ),
              ),
              
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _useToken(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Use Token'),
        content: const Text('Are you sure you want to mark this token as used?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Use Token'),
          ),
        ],
      ),
    );

    if (result == true) {
      final tokenService = Provider.of<TokenService>(context, listen: false);
      final success = await tokenService.useToken(token.id);
      
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Token used successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to use token')),
        );
      }
    }
  }

  String _getStatusText(TokenStatus status) {
    switch (status) {
      case TokenStatus.active:
        return 'Active';
      case TokenStatus.used:
        return 'Used';
      case TokenStatus.expired:
        return 'Expired';
    }
  }

  Color _getStatusColor(TokenStatus status) {
    switch (status) {
      case TokenStatus.active:
        return AppColors.secondary;
      case TokenStatus.used:
        return AppColors.tertiary;
      case TokenStatus.expired:
        return AppColors.error;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}