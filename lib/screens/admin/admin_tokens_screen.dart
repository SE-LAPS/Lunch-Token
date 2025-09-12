import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/admin_service.dart';
import '../../utils/constants.dart';

class AdminTokensScreen extends StatefulWidget {
  const AdminTokensScreen({Key? key}) : super(key: key);

  @override
  State<AdminTokensScreen> createState() => _AdminTokensScreenState();
}

class _AdminTokensScreenState extends State<AdminTokensScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Token Management'),
        backgroundColor: AppColors.surface,
      ),
      body: Consumer<AdminService>(
        builder: (context, adminService, _) {
          if (adminService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final tokens = adminService.allTokens;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tokens.length,
            itemBuilder: (context, index) {
              final token = tokens[index];
              final user = adminService.getUserById(token.userId);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(token.status).withOpacity(0.1),
                    child: Icon(
                      _getStatusIcon(token.status),
                      color: _getStatusColor(token.status),
                    ),
                  ),
                  title: Text(token.tokenNumber),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('User: ${user?.name ?? 'Unknown'}'),
                      Text('Status: ${token.status.toString().split('.').last}'),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Purchased',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${token.purchaseDate.month}/${token.purchaseDate.day}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(TokenStatus status) {
    switch (status) {
      case TokenStatus.active:
        return AppColors.success;
      case TokenStatus.used:
        return AppColors.primary;
      case TokenStatus.expired:
        return AppColors.error;
    }
  }

  IconData _getStatusIcon(TokenStatus status) {
    switch (status) {
      case TokenStatus.active:
        return Icons.check_circle;
      case TokenStatus.used:
        return Icons.check;
      case TokenStatus.expired:
        return Icons.cancel;
    }
  }
} 