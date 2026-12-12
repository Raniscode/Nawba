import 'package:flutter/material.dart';

import '../theme/app_tone.dart';

/// Small rounded pill. `tone` is one of `blue`, `teal`, `amber`, `red`, `grey`.
///
/// `StatusChip('Ouvert', tone: 'teal')`
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.tone = 'blue', this.icon});

  final String label;
  final String tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = AppTone.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: colors.foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
