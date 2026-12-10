import 'package:flutter/material.dart';

/// Nawba design tokens. Use these in screens instead of raw hex values.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0D47C0);
  static const Color navy = Color(0xFF0B1F4B);
  static const Color bg = Color(0xFFF6F8FE);

  /// Alias of [bg] (used by the staff screens).
  static const Color background = bg;
  static const Color softBlue = Color(0xFFE8F0FF);
  static const Color teal = Color(0xFF12A594);
  static const Color tealSoft = Color(0xFFD9F5F0);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFFFFF1D1);
  static const Color amberDark = Color(0xFFB45309);
  static const Color orangeBtn = Color(0xFFF29A1F);
  static const Color red = Color(0xFFD92D20);
  static const Color redSoft = Color(0xFFFDE8E8);
  static const Color muted = Color(0xFF5B6B86);

  /// 1px soft border of cards and inputs.
  static const Color border = Color(0xFFE3E9F7);

  /// White surface of cards and sheets.
  static const Color surface = Colors.white;

  /// Neutral chip background.
  static const Color greySoft = Color(0xFFEEF1F6);

  /// Dark background of the QR scan screen.
  static const Color scanBg = Color(0xFF0A1330);
}
