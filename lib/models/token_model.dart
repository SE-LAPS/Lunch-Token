import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class TokenModel {
  final String id;
  final String userId;
  final String tokenNumber;
  final DateTime purchaseDate;
  final DateTime validUntil;
  final TokenStatus status;
  final DateTime? usedAt;

  TokenModel({
    required this.id,
    required this.userId,
    required this.tokenNumber,
    required this.purchaseDate,
    required this.validUntil,
    required this.status,
    this.usedAt,
  });

  factory TokenModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDateTime(dynamic value) {
      if (value is DateTime) {
        return value;
      } else if (value is String) {
        return DateTime.parse(value);
      } else if (value is Timestamp) {
        return value.toDate();
      } else {
        return DateTime.now();
      }
    }

    DateTime? parseOptionalDateTime(dynamic value) {
      if (value == null) return null;
      return parseDateTime(value);
    }

    return TokenModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      tokenNumber: map['tokenNumber'] ?? '',
      purchaseDate: parseDateTime(map['purchaseDate']),
      validUntil: parseDateTime(map['validUntil']),
      status: TokenStatus.values.firstWhere(
        (e) => e.toString() == 'TokenStatus.${map['status']}',
        orElse: () => TokenStatus.active,
      ),
      usedAt: parseOptionalDateTime(map['usedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'tokenNumber': tokenNumber,
      'purchaseDate': purchaseDate.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'status': status.toString().split('.').last,
      'usedAt': usedAt?.toIso8601String(),
    };
  }

  bool get isActive => status == TokenStatus.active && DateTime.now().isBefore(validUntil);
  bool get isExpired => DateTime.now().isAfter(validUntil);
}