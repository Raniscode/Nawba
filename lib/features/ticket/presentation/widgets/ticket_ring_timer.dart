import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../ticket_l10n_ext.dart';

class RingPainter extends CustomPainter {
  final double progress;

  RingPainter(this.progress);

  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(8, 8, s.width - 16, s.height - 16);
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = AppColors.amberSoft;
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = AppColors.amber;
    c.drawArc(r, 0, 6.2832, false, bg);
    c.drawArc(r, -1.5708, 6.2832 * progress.clamp(0.0, 1.0), false, fg);
  }

  @override
  bool shouldRepaint(RingPainter o) => o.progress != progress;
}

class TicketRingTimer extends StatelessWidget {
  final int secondsLeft;

  const TicketRingTimer(this.secondsLeft, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 130,
      child: CustomPaint(
        painter: RingPainter(secondsLeft / 21),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '00:${secondsLeft.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.timeRemainingLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
