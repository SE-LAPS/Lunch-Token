import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';
import '../services/token_service.dart';
import '../models/token_model.dart';
import '../utils/constants.dart';
import '../widgets/token_card.dart';
import 'token_detail_screen.dart';

class TokenHistoryScreen extends StatefulWidget {
  const TokenHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TokenHistoryScreen> createState() => _TokenHistoryScreenState();
}

class _TokenHistoryScreenState extends State<TokenHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Token History'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // Implement filter functionality
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Active'),
            Tab(text: 'Used'),
            Tab(text: 'Expired'),
          ],
        ),
      ),
      body: Consumer<TokenService>(
        builder: (context, tokenService, _) {
          if (tokenService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _TokenList(tokens: tokenService.tokens),
              _TokenList(tokens: tokenService.activeTokens),
              _TokenList(tokens: tokenService.usedTokens),
              _TokenList(tokens: tokenService.expiredTokens),
            ],
          );
        },
      ),
    );
  }
}

class _TokenList extends StatelessWidget {
  final List<TokenModel> tokens;

  const _TokenList({required this.tokens});

  @override
  Widget build(BuildContext context) {
    if (tokens.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No tokens found',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tokens.length,
      itemBuilder: (context, index) {
        final token = tokens[index];
        return TokenCard(
          token: token,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TokenDetailScreen(token: token),
              ),
            );
          },
        );
      },
    );
  }
}