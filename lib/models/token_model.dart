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
    return TokenModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      tokenNumber: map['tokenNumber'] ?? '',
      purchaseDate: DateTime.parse(map['purchaseDate']),
      validUntil: DateTime.parse(map['validUntil']),
      status: TokenStatus.values.firstWhere(
        (e) => e.toString() == 'TokenStatus.${map['status']}',
      ),
      usedAt: map['usedAt'] != null ? DateTime.parse(map['usedAt']) : null,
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