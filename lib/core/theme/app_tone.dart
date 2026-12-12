import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Background / foreground pair for a semantic tone used by [StatusChip] and
/// [InfoBanner]. Tones: `blue`, `teal`, `amber`, `red`, `grey`.
class AppTone {
  const AppTone._(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static const AppTone blue = AppTone._(AppColors.softBlue, AppColors.primary);
  static const AppTone teal = AppTone._(AppColors.tealSoft, AppColors.teal);
  static const AppTone amber = AppTone._(
    AppColors.amberSoft,
    AppColors.amberDark,
  );
  static const AppTone red = AppTone._(AppColors.redSoft, AppColors.red);
  static const AppTone grey = AppTone._(AppColors.greySoft, AppColors.muted);

  /// Resolves a tone name; unknown names fall back to `blue`.
  static AppTone of(String tone) {
    switch (tone) {
      case 'teal':
        return teal;
      case 'amber':
        return amber;
      case 'red':
        return red;
      case 'grey':
      case 'gray':
        return grey;
      default:
        return blue;
    }
  }
}
