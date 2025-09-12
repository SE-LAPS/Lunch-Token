import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors - Original orange theme
  static const Color primary = Color(0xFFFF6B35);        // Original orange
  static const Color primaryDark = Color(0xFFE55A2B);    // Darker orange
  static const Color primaryLight = Color(0xFFFF8A65);   // Lighter orange
  static const Color primaryAccent = Color(0xFFFF7043);  // Orange accent
  
  // Secondary colors
  static const Color secondary = Color(0xFF2ECC71);      // Original green
  static const Color secondaryDark = Color(0xFF27AE60);  // Darker green
  static const Color secondaryLight = Color(0xFF58D68D); // Lighter green
  
  // Tertiary colors
  static const Color tertiary = Color(0xFF3498DB);       // Original blue
  static const Color tertiaryDark = Color(0xFF2980B9);   // Darker blue
  static const Color tertiaryLight = Color(0xFF5DADE2);  // Lighter blue
  
  // Neutral colors
  static const Color background = Color(0xFFFAFAFC);     // Cool gray-50
  static const Color backgroundDark = Color(0xFFF8FAFC); // Slate-50
  static const Color surface = Color(0xFFFFFFFF);        // White
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Slate-100
  static const Color surfaceContainer = Color(0xFFE2E8F0); // Slate-200
  
  // Text colors
  static const Color textPrimary = Color(0xFF0F172A);    // Slate-900
  static const Color textSecondary = Color(0xFF475569);  // Slate-600
  static const Color textTertiary = Color(0xFF94A3B8);   // Slate-400
  static const Color textDisabled = Color(0xFFCBD5E1);   // Slate-300
  
  // Status colors
  static const Color success = Color(0xFF2ECC71);        // Original green
  static const Color warning = Color(0xFFF39C12);        // Orange warning
  static const Color error = Color(0xFFE74C3C);          // Original red
  static const Color info = Color(0xFF3498DB);           // Original blue
  
  // Interactive states
  static const Color hover = Color(0xFFF8FAFC);          // Slate-50
  static const Color pressed = Color(0xFFE2E8F0);        // Slate-200
  static const Color focus = Color(0xFF6366F1);          // Primary
  
  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFFFF6B35), // Original orange
    Color(0xFFFF8A65), // Lighter orange
  ];
  
  static const List<Color> secondaryGradient = [
    Color(0xFF2ECC71), // Original green
    Color(0xFF58D68D), // Lighter green
  ];
  
  static const List<Color> backgroundGradient = [
    Color(0xFFFAFAFC), // Cool gray-50
    Color(0xFFFFFFFF), // White
  ];
}

class AppTypography {
  // Font family
  static const String fontFamily = 'Inter';
  
  // Font weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extrabold = FontWeight.w800;
  
  // Display styles
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57,
    fontWeight: bold,
    letterSpacing: -0.25,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle displayMedium = TextStyle(
    fontSize: 45,
    fontWeight: bold,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle displaySmall = TextStyle(
    fontSize: 36,
    fontWeight: bold,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  
  // Headline styles
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: bold,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: semibold,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24,
    fontWeight: semibold,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  
  // Title styles
  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: semibold,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: medium,
    letterSpacing: 0.15,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: medium,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );
  
  // Label styles
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: medium,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: medium,
    letterSpacing: 0.5,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: medium,
    letterSpacing: 0.5,
    color: AppColors.textSecondary,
  );
  
  // Body styles
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: regular,
    letterSpacing: 0.15,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: regular,
    letterSpacing: 0.25,
    color: AppColors.textSecondary,
    height: 1.4,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: regular,
    letterSpacing: 0.4,
    color: AppColors.textSecondary,
    height: 1.3,
  );
}

class AppSpacing {
  // Base spacing unit (4px)
  static const double base = 4.0;
  
  // Spacing scale
  static const double xs = base;           // 4px
  static const double sm = base * 2;       // 8px
  static const double md = base * 3;       // 12px
  static const double lg = base * 4;       // 16px
  static const double xl = base * 5;       // 20px
  static const double xxl = base * 6;      // 24px
  static const double xxxl = base * 8;     // 32px
  static const double huge = base * 10;    // 40px
  static const double massive = base * 12; // 48px
  
  // Component specific spacing
  static const double cardPadding = lg;
  static const double sectionSpacing = xxl;
  static const double screenPadding = lg;
  static const double buttonPadding = md;
}

class AppBorderRadius {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double circle = 50.0;
}

class AppShadows {
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];
  
  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1A000000), // 10% black
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];
  
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x26000000), // 15% black
      blurRadius: 15,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x33000000), // 20% black
      blurRadius: 25,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x1A000000), // 10% black
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];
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

class AppDurations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration splash = Duration(milliseconds: 4000);
}

class AppCurves {
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve bounceIn = Curves.bounceIn;
  static const Curve bounceOut = Curves.bounceOut;
  static const Curve elasticOut = Curves.elasticOut;
}

enum TokenStatus { active, used, expired }

class TokenLimits {
  static const int dailyLimit = 2;
  static const int tokenValidityHours = 12;
}