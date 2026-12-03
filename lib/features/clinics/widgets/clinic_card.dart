import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../clinic.dart';

/// Clinic summary card of the clinics list.
class ClinicCard extends StatelessWidget {
  const ClinicCard({super.key, required this.clinic});

  final Clinic clinic;

  static IconData iconFor(String category) {
    switch (category) {
      case 'Pédiatrie':
        return Icons.child_care;
      case 'Cardiologie':
        return Icons.monitor_heart_outlined;
      case 'Laboratoire':
        return Icons.science_outlined;
      case 'Imagerie':
        return Icons.medical_information_outlined;
      default:
        return Icons.local_hospital_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paused = clinic.isPaused;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: paused ? AppColors.amberSoft : AppColors.softBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  iconFor(clinic.category),
                  color: paused ? AppColors.amberDark : AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinic.name,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      clinic.specialty,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(
                clinic.status,
                tone: paused ? 'amber' : 'teal',
                icon: paused ? Icons.pause_circle_outline : null,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.muted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  clinic.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          if (paused && clinic.pauseNote != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.amberDark,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      clinic.pauseNote!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.amberDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  icon: Icons.groups_outlined,
                  value: '${clinic.waiting}',
                  label: 'en attente',
                ),
              ),
              Expanded(
                child: _Metric(
                  icon: Icons.timer_outlined,
                  value: clinic.eta,
                  label: 'estimé',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  paused ? clinic.updated : 'mis à jour ${clinic.updated}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: paused ? FontWeight.w700 : FontWeight.w400,
                    color: paused ? AppColors.amberDark : AppColors.muted,
                  ),
                ),
              ),
              FilledButton.tonal(
                onPressed: () => Navigator.pushNamed(
                  context,
                  Routes.clinicDetail,
                  arguments: clinic,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.softBlue,
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Voir file d'attente",
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
              children: [
                TextSpan(
                  text: ' $label',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
