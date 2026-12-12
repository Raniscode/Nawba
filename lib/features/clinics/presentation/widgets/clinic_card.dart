import 'package:flutter/material.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/clinic.dart';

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
    final l10n = AppLocalizations.of(context)!;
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
                paused ? l10n.paused : l10n.openNow,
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
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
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
                  sentence: l10n.waitingCount(clinic.waiting),
                ),
              ),
              Expanded(
                child: _Metric(
                  icon: Icons.timer_outlined,
                  value: clinic.eta,
                  sentence: l10n.etaLabel(clinic.eta),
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
                  paused ? clinic.updated : l10n.updatedLabel(clinic.updated),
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
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  l10n.viewQueueBtn,
                  style: const TextStyle(fontWeight: FontWeight.w700),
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
  const _Metric({
    required this.icon,
    required this.value,
    required this.sentence,
  });

  final IconData icon;

  /// Bolded part of [sentence], e.g. `4` in `4 en attente`.
  final String value;
  final String sentence;

  @override
  Widget build(BuildContext context) {
    final at = sentence.indexOf(value);
    final before = at < 0 ? '' : sentence.substring(0, at);
    final after = at < 0 ? sentence : sentence.substring(at + value.length);
    const muted = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.muted,
    );
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: before, style: muted),
                if (at >= 0)
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                TextSpan(text: after, style: muted),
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
