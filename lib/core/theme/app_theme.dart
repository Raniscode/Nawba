import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Global Material 3 theme of the app.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    );
  }
}
