import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Numeric keypad (1-9, blank, 0, backspace) replacing the system keyboard.
class OtpKeypad extends StatelessWidget {
  const OtpKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.eraseLabel = 'Effacer',
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  /// Screen-reader label of the backspace key.
  final String eraseLabel;

  static const _letters = {
    '2': 'ABC',
    '3': 'DEF',
    '4': 'GHI',
    '5': 'JKL',
    '6': 'MNO',
    '7': 'PQRS',
    '8': 'TUV',
    '9': 'WXYZ',
  };
  static const _keys = [
    '1', '2', '3', //
    '4', '5', '6', //
    '7', '8', '9', //
    '', '0', '<',
  ];
  static const _keyHeight = 52.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < 4; row++) ...[
          if (row > 0) const SizedBox(height: _gap),
          Row(
            children: [
              for (var col = 0; col < 3; col++) ...[
                if (col > 0) const SizedBox(width: _gap),
                Expanded(child: _key(_keys[row * 3 + col])),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _key(String key) {
    if (key.isEmpty) return const SizedBox(height: _keyHeight);
    final isBackspace = key == '<';
    return Material(
      color: isBackspace ? Colors.transparent : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('otp-key-$key'),
        borderRadius: BorderRadius.circular(12),
        onTap: isBackspace ? onBackspace : () => onDigit(key),
        child: SizedBox(
          height: _keyHeight,
          child: Center(
            child: isBackspace
                ? Icon(
                    Icons.backspace_outlined,
                    color: AppColors.navy,
                    semanticLabel: eraseLabel,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        key,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          height: 1.1,
                        ),
                      ),
                      if (_letters[key] != null)
                        Text(
                          _letters[key]!,
                          style: const TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
