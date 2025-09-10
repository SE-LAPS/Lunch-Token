import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/token_model.dart';
import '../utils/constants.dart';

class TokenCard extends StatelessWidget {
  final TokenModel token;
  final VoidCallback onTap;

  const TokenCard({
    Key? key,
    required this.token,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.receipt,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.lunchToken,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      token.tokenNumber,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM d, y').format(token.purchaseDate),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(token.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(token.status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _getStatusColor(token.status),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (token.status == TokenStatus.active)
                    Text(
                      'Valid until ${DateFormat('h:mm a').format(token.validUntil)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (token.status == TokenStatus.used && token.usedAt != null)
                    Text(
                      'Used at ${DateFormat('h:mm a').format(token.usedAt!)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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