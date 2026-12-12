import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../core/models/return_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/my_progress_button.dart';
import '../../../core/widgets/my_snack_bar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../data/data/models/staff_models.dart';
import '../../data/logic/staff_queue_cubit.dart';
import '../../logic/staff_queue_state.dart';
import '../widgets/walk_in_sheet.dart';

class QueueDashboardScreen extends StatelessWidget {
  const QueueDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<StaffQueueCubit, StaffQueueState>(
      listenWhen: (prev, curr) =>
          (ModalRoute.of(context)?.isCurrent ?? false) &&
          curr.feedbackMessage != null &&
          curr.feedbackMessage != prev.feedbackMessage,
      listener: (context, state) {
        MySnackBar.show(
          context,
          ReturnResult(
            state: state.feedbackSuccess,
            message: state.feedbackMessage!,
          ),
        );
        context.read<StaffQueueCubit>().clearFeedback();
      },
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () => context.read<StaffQueueCubit>().loadQueue(),
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 96),
            children: [
              // Offline & Pending Sync Banner
              if (state.isOffline || state.pendingSyncCount > 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        state.isOffline ? Icons.wifi_off : Icons.sync_problem,
                        color: Colors.amber.shade900,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.pendingSyncCount > 0
                              ? '${l10n.pendingSyncLabel} (${state.pendingSyncCount})'
                              : l10n.offlineModeLabel,
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (state.pendingSyncCount > 0 && !state.isOffline)
                        TextButton.icon(
                          onPressed: () => context
                              .read<StaffQueueCubit>()
                              .syncPendingActions(),
                          icon: const Icon(Icons.sync, size: 18),
                          label: Text(l10n.syncNowBtn),
                        ),
                    ],
                  ),
                ),

              // Now Serving Card
              _NowServingCard(
                currentPatient: state.currentPatient,
                isPaused: state.isPaused,
                waitingCount: state.waitingList.length,
              ),
              const SizedBox(height: 16),

              // Primary Action Row: Next Patient + Walk-In
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: MyProgressButton(
                      label: l10n.nextPatientBtn,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () =>
                          context.read<StaffQueueCubit>().callNextPatient(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.navy,
                        side: const BorderSide(color: AppColors.navy),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => WalkInSheet.show(context),
                      icon: const Icon(Icons.person_add_outlined, size: 19),
                      label: Text(
                        l10n.walkinBtn,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Waiting List Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.waitingQueueTitle} (${state.waitingList.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        context.read<StaffQueueCubit>().togglePause(),
                    icon: Icon(
                      state.isPaused ? Icons.play_arrow : Icons.pause,
                      size: 18,
                    ),
                    label: Text(
                      state.isPaused ? l10n.resumeQueueBtn : l10n.pauseQueueBtn,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.waitingList.isEmpty)
                SoftCard(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        l10n.emptyQueueLabel,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                  ),
                )
              else
                ...state.waitingList.map(
                  (patient) => _WaitingPatientTile(patient: patient),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NowServingCard extends StatelessWidget {
  final QueuePatient? currentPatient;
  final bool isPaused;
  final int waitingCount;

  const _NowServingCard({
    required this.currentPatient,
    required this.isPaused,
    required this.waitingCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SoftCard(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.nowServing,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPaused
                        ? Colors.orange.shade100
                        : AppColors.teal.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPaused ? l10n.paused : l10n.openNow,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isPaused ? Colors.orange.shade900 : AppColors.teal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (currentPatient != null) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      currentPatient!.ticketNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentPatient!.patientName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentPatient!.specialty,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.absentBtn,
                    onPressed: () => context.read<StaffQueueCubit>().markAbsent(
                      currentPatient!.id,
                    ),
                    icon: const Icon(
                      Icons.person_off_outlined,
                      color: AppColors.red,
                    ),
                  ),
                ],
              ),
            ] else
              Text(
                l10n.noActivePatientLabel,
                style: TextStyle(color: Colors.grey.shade600),
              ),
          ],
        ),
      ),
    );
  }
}

class _WaitingPatientTile extends StatelessWidget {
  final QueuePatient patient;

  const _WaitingPatientTile({required this.patient});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: patient.isPriority
                      ? AppColors.red.withOpacity(0.12)
                      : AppColors.teal.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  patient.ticketNumber,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: patient.isPriority ? AppColors.red : AppColors.teal,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            patient.patientName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.navy,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (patient.isWalkIn) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.walkinBadge,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.blueGrey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${patient.specialty} • ~${patient.etaMinutes} min',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.priorityBtn,
                onPressed: () =>
                    context.read<StaffQueueCubit>().togglePriority(patient.id),
                icon: Icon(
                  patient.isPriority ? Icons.star_rounded : Icons.star_outline,
                  color: patient.isPriority ? AppColors.red : Colors.grey,
                ),
              ),
              IconButton(
                tooltip: l10n.absentBtn,
                onPressed: () =>
                    context.read<StaffQueueCubit>().markAbsent(patient.id),
                icon: const Icon(
                  Icons.person_off_outlined,
                  color: AppColors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
