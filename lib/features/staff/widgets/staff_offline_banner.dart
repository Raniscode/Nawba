import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../staff_queue_service.dart';

class StaffOfflineBanner extends StatefulWidget {
  const StaffOfflineBanner({super.key});

  @override
  State<StaffOfflineBanner> createState() => _StaffOfflineBannerState();
}

class _StaffOfflineBannerState extends State<StaffOfflineBanner> {
  bool _dismissed = false;
  bool _wasOffline = false;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StaffQueueService>();

    if (!service.offline) {
      _wasOffline = false;
      _dismissed = false;
      return const SizedBox.shrink();
    }

    if (!_wasOffline && service.offline) {
      _wasOffline = true;
      _dismissed = false;
    }

    if (_dismissed) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.softBlue,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.navy,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Mode Hors-Ligne',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text:
                          '  •  ${service.pendingActions} action${service.pendingActions > 1 ? 's' : ''} en cache',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _dismissed = true;
                });
              },
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}