import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../ticket/presentation/ticket_l10n_ext.dart';
import '../../data/models/visit_record.dart';

class HistoryCard extends StatelessWidget {
  final VisitRecord record;

  const HistoryCard({super.key, required this.record});

  String _statusLabel(BuildContext context) {
    switch (record.status) {
      case VisitStatus.done:
        return context.statusDone;
      case VisitStatus.cancelled:
        return context.statusCancelled;
      case VisitStatus.released:
        return context.statusReleased;
    }
  }

  String _detailLabel(BuildContext context) {
    switch (record.status) {
      case VisitStatus.done:
        return context.realWaitDetail(record.waitDurationMin);
      case VisitStatus.cancelled:
        return context.isArabic
            ? 'السبب: ظرف طارئ'
            : 'Motif : empêchement imprévu';
      case VisitStatus.released:
        return context.isArabic
            ? 'تم تجاوز مهلة التأكيد (5 د)'
            : 'Délai de confirmation de 5 min dépassé';
    }
  }

  String get _statusTone {
    switch (record.status) {
      case VisitStatus.done:
        return 'teal';
      case VisitStatus.cancelled:
        return 'grey';
      case VisitStatus.released:
        return 'amber';
    }
  }

  IconData get _leadingIcon {
    switch (record.status) {
      case VisitStatus.done:
        return Icons.medical_services_outlined;
      case VisitStatus.cancelled:
        return Icons.science_outlined;
      case VisitStatus.released:
        return Icons.monitor_heart_outlined;
    }
  }

  Color get _iconBg {
    switch (record.status) {
      case VisitStatus.done:
        return AppColors.softBlue;
      case VisitStatus.cancelled:
        return AppColors.bg;
      case VisitStatus.released:
        return AppColors.amberSoft;
    }
  }

  Color get _iconColor {
    switch (record.status) {
      case VisitStatus.done:
        return AppColors.primary;
      case VisitStatus.cancelled:
        return AppColors.muted;
      case VisitStatus.released:
        return AppColors.amber;
    }
  }

  void _showVisitDetailSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sheetContext.visitDetailSheetTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SoftCard(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              record.clinicName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          StatusChip(
                            _statusLabel(sheetContext),
                            tone: _statusTone,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        label: sheetContext.ticketLabel,
                        value: '#${record.ticketNumber}',
                      ),
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: sheetContext.dateLabel,
                        value: record.visitDate,
                      ),
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: sheetContext.trackingLabel,
                        value: _detailLabel(sheetContext),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsetsDirectional.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          sheetContext.privacyShort,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_leadingIcon, color: _iconColor, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.clinicName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      record.specialty,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(_statusLabel(context), tone: _statusTone),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '#${record.ticketNumber}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.visitDate,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          record.status == VisitStatus.done
                              ? Icons.schedule_rounded
                              : Icons.info_outline_rounded,
                          size: 14,
                          color: record.status == VisitStatus.released
                              ? AppColors.amber
                              : AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _detailLabel(context),
                            style: TextStyle(
                              fontSize: 12,
                              color: record.status == VisitStatus.released
                                  ? AppColors.amber
                                  : AppColors.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => _showVisitDetailSheet(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 6,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                context.visitDetailBtn,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}
