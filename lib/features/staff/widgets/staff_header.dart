
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../staff_queue_service.dart';

class StaffHeader extends StatelessWidget {
  const StaffHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StaffQueueService>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE3E9F7)),
        ),
      ),
      child: Row(
        children: [
          const AppLogo(),
          const SizedBox(width: 6),
          const Text(
            '• STAFF',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            offset: const Offset(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (value) {
              if (value == 'offline') {
                final msg = context
                    .read<StaffQueueService>()
                    .setOffline(!service.offline);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              } else if (value == 'quit') {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.login,
                  (r) => false,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                enabled: false,
                value: 'role',
                child: Text(
                  'Mme Amel, Secrétariat',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'offline',
                child: Row(
                  children: [
                    Icon(
                      service.offline
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      size: 18,
                      color: AppColors.navy,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      service.offline ? 'Repasser en ligne' : 'Mode hors-ligne',
                    ),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'quit',
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      size: 18,
                      color: AppColors.red,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Quitter le mode secrétariat',
                      style: TextStyle(color: AppColors.red),
                    ),
                  ],
                ),
              ),
            ],
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
