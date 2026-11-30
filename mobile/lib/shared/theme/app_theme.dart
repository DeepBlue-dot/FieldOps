// Shared theme — enterprise colors, typography, spacing, and subtle elevation

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const primary = Color(0xFF1769AA);
  static const primaryLight = Color(0xFF227BC2);
  static const primaryDark = Color(0xFF124B7C);
  static const primaryContainer = Color(0xFFEAF3FB);
  static const secondary = Color(0xFF00897B);
  static const secondaryContainer = Color(0xFFE0F2F1);

  // Typography & Surfaces
  static const background = Color(0xFFF5F7FA);
  static const surface = Color(0xFFF5F7FA);
  static const surfaceSubtle = Color(0xFFF8FAFC);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);
  static const textPrimary = Color(0xFF172033);
  static const textSecondary = Color(0xFF707B8A);

  // Semantic Status
  static const success = Color(0xFF219653);
  static const warning = Color(0xFFE9A23B);
  static const error = Color(0xFFD64545);

  // Attendance Status
  static const clockedIn = success;
  static const onBreak = warning;
  static const completed = primary;
  static const notStarted = Color(0xFF64748B);

  // Sync Status
  static const synced = success;
  static const pending = warning;
  static const rejected = error;
  static const review = warning;

  // Offline
  static const offlineBackground = Color(0xFFD97706);
  static const offlineForeground = Colors.white;
}

class AppGradients {
  AppGradients._();

  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primaryLight],
  );

  static const heroBrand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0E3F6B), AppColors.primary, Color(0xFF2884CC)],
    stops: [0.0, 0.55, 1.0],
  );

  static const brandVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primaryDark, AppColors.primaryLight],
  );

  static LinearGradient status(Color color) => LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [color.withAlpha(46), color.withAlpha(18)],
  );
}

class AppShadows {
  AppShadows._();

  static const card = [
    BoxShadow(
      color: Color(0x0F124B7C),
      blurRadius: 16,
      offset: Offset(0, 5),
    ),
  ];

  static const cardElevated = [
    BoxShadow(
      color: Color(0x1C124B7C),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const cardSubtle = [
    BoxShadow(
      color: Color(0x06172033),
      blurRadius: 6,
      offset: Offset(0, 1),
    ),
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      color: AppColors.card,
      shadowColor: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.card,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
  );
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}
