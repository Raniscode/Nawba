import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Row of [length] code boxes (max 46x56). The next box to fill is outlined.
class OtpCodeBoxes extends StatelessWidget {
  const OtpCodeBoxes({super.key, required this.code, this.length = 6});

  final String code;
  final int length;

  static const _maxWidth = 46.0;
  static const _height = 56.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - _gap * (length - 1);
        final width = (available / length).clamp(32.0, _maxWidth);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              _box(i, width),
            ],
          ],
        );
      },
    );
  }

  Widget _box(int i, double width) {
    final isActive = i == code.length;
    final isFilled = i < code.length;
    return AnimatedContainer(
      key: ValueKey('otp-box-$i'),
      duration: const Duration(milliseconds: 150),
      width: width,
      height: _height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFilled ? AppColors.softBlue : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.border,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Text(
        isFilled ? code[i] : '',
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    );
  }
}
