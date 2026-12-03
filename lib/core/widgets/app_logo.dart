import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Nawba logo: blue rounded square with a white plus and a teal dot,
/// optionally followed by the word "Nawba".
///
/// `AppLogo()` for top bars, `AppLogo(size: 72, showText: false)` for login.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 30, this.showText = true});

  /// Side of the blue square.
  final double size;
  final bool showText;

  @override
  Widget build(BuildContext context) {
    final dot = size * 0.26;
    final mark = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(size * 0.3),
            ),
            child: Icon(
              Icons.add_rounded,
              color: Colors.white,
              size: size * 0.72,
            ),
          ),
          Positioned(
            right: -dot * 0.2,
            top: -dot * 0.2,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: AppColors.teal,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: size * 0.04),
              ),
            ),
          ),
        ],
      ),
    );
    if (!showText) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.3),
        Text(
          'Nawba',
          style: TextStyle(
            fontSize: size * 0.62,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}
