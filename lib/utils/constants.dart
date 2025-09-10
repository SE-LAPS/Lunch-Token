import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFFF6B35);
  static const Color secondary = Color(0xFF2ECC71);
  static const Color tertiary = Color(0xFF3498DB);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFE74C3C);
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
}

class AppStrings {
  static const String appName = 'Lunch Token';
  static const String home = 'Home';
  static const String history = 'History';
  static const String profile = 'Profile';
  static const String lunchToken = 'Lunch Token';
  static const String tokenBalance = 'Token Balance';
  static const String buyToken = 'Buy Token';
  static const String viewToken = 'View Token';
  static const String canteenMenu = 'Canteen Menu';
  static const String quickActions = 'Quick Actions';
  static const String tokenUsage = 'Token Usage';
  static const String viewStatistics = 'View your token statistics';
}

enum TokenStatus { active, used, expired }

class TokenLimits {
  static const int dailyLimit = 2;
  static const int tokenValidityHours = 12;
}