import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/return_result.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/my_confirmation_dialog.dart';
import '../../../../core/widgets/my_progress_button.dart';
import '../../../../core/widgets/my_snack_bar.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../history/logic/history_cubit.dart';
import '../../data/models/active_ticket.dart';
import '../../logic/ticket_cubit.dart';
import '../../logic/ticket_state.dart';
import '../ticket_l10n_ext.dart';
import '../widgets/ticket_big_card.dart';
import '../widgets/ticket_empty_state.dart';
import '../widgets/ticket_ring_timer.dart';
import '../widgets/ticket_toast_banner.dart';
import '../widgets/ticket_travel_card.dart';

class MyTicketScreen extends StatefulWidget {
  const MyTicketScreen({super.key});

  @override
  State<MyTicketScreen> createState() => _MyTicketScreenState();
}

class _MyTicketScreenState extends State<MyTicketScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<TicketCubit>();
    if (cubit.state.ticket == null && !cubit.state.isLoading) {
      cubit.loadActiveTicket();
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await MyConfirmationDialog.show(
      context,
      title: context.cancelDialogTitle,
      message: context.cancelDialogMessage,
      confirmLabel: context.confirmBtn,
      cancelLabel: context.cancelBtn,
    );
    if (confirmed && context.mounted) {
      final res = await context.read<TicketCubit>().cancelTicket();
      if (context.mounted && res.message.isNotEmpty) {
        MySnackBar.show(context, res);
      }
    }
  }

  Future<void> _confirmCedePlace(BuildContext context) async {
    final confirmed = await MyConfirmationDialog.show(
      context,
      title: context.cedeDialogTitle,
      message: context.cedeDialogMessage,
      confirmLabel: context.cedeConfirmBtn,
      cancelLabel: context.cancelBtn,
    );
    if (confirmed && context.mounted) {
      await context.read<TicketCubit>().cedePlace();
    }
  }

  String _formattedFcmBadge(BuildContext context) {
    final token = PreferencesService.instance.getFcmToken();
    if (token == null || token.trim().isEmpty) {
      return context.fcmEmulatorReady;
    }
    final short = token.length > 12 ? '${token.substring(0, 12)}...' : token;
    return 'FCM: $short';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TicketCubit, TicketState>(
      listenWhen: (previous, current) =>
          (ModalRoute.of(context)?.isCurrent ?? false) &&
          current.toastMessage != null &&
          current.toastMessage != previous.toastMessage,
      listener: (context, state) {
        MySnackBar.show(
          context,
          ReturnResult(state: true, message: state.toastMessage!),
        );
        context.read<TicketCubit>().dismissToast();
      },
      builder: (context, state) {
        if (state.isLoading && state.ticket == null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: Column(
                children: [
                  AppTopBar(context.myTicketTitle),
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            ),
          );
        }

        final ticket = state.ticket;
        if (ticket == null) {
          return const TicketEmptyState();
        }

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: Column(
              children: [
                AppTopBar(context.myTicketTitle),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.toastMessage != null)
                          TicketToastBanner(
                            message: state.toastMessage!,
                            detail: state.toastDetail,
                            onDismiss: () =>
                                context.read<TicketCubit>().dismissToast(),
                          ),
                        _buildSyncStrip(context, ticket),
                        const SizedBox(height: 12),
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment<bool>(
                              value: false,
                              icon: const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                              ),
                              label: Text(context.normalStateLabel),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              icon: const Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                              ),
                              label: Text(context.urgentAlertLabel),
                            ),
                          ],
                          selected: {state.urgentMode},
                          onSelectionChanged: (v) => context
                              .read<TicketCubit>()
                              .setUrgentMode(v.first),
                        ),
                        const SizedBox(height: 16),
                        if (state.urgentMode)
                          ..._buildUrgentWidgets(context, state, ticket)
                        else
                          ..._buildNormalWidgets(context, state, ticket),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSyncStrip(BuildContext context, ActiveTicket ticket) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.teal,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.syncedUpdatedAgo(ticket.updatedAgo),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              final res = await context.read<TicketCubit>().refresh();
              if (context.mounted && res.message.isNotEmpty) {
                MySnackBar.show(context, res);
              }
            },
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(context.refreshBtn),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNormalWidgets(
    BuildContext context,
    TicketState state,
    ActiveTicket ticket,
  ) {
    return [
      SoftCard(
        padding: const EdgeInsetsDirectional.all(14),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.softBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.clinicName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ticket.specialty,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.teal,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        context.algiersCenter,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      TicketBigCard(ticket: ticket),
      const SizedBox(height: 14),
      TicketTravelCard(
        travelMinutes: ticket.travelMinutes,
        leaveAt: state.leaveAt,
        onDecrement: () => context.read<TicketCubit>().adjustTravel(-5),
        onIncrement: () => context.read<TicketCubit>().adjustTravel(5),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: MyProgressButton(
              label: context.refreshBtn,
              icon: Icons.refresh_rounded,
              color: AppColors.primary,
              onPressed: () => context.read<TicketCubit>().refresh(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _confirmCancel(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.red),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                context.cancelTicketBtn,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      InfoBanner(
        icon: Icons.menu_book,
        title: context.healthBookTitle,
        body: context.healthBookBody,
        tone: 'blue',
      ),
    ];
  }

  List<Widget> _buildUrgentWidgets(
    BuildContext context,
    TicketState state,
    ActiveTicket ticket,
  ) {
    return [
      Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.amberSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.amber.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.priority_high_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.urgentBannerTitle,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.amber,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.urgentBannerHeadline(ticket.remainingPatients),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.urgentBannerSub,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.amber.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    size: 14,
                    color: AppColors.teal,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _formattedFcmBadge(context),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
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
      const SizedBox(height: 14),
      SoftCard(
        padding: const EdgeInsetsDirectional.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ticket.clinicName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                StatusChip(
                  context.remainingChipLabel(ticket.remainingPatients),
                  tone: 'amber',
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              context.yourTicketUpper,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ticket.number,
              style: const TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.nowServingLabel(ticket.nowServing),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            TicketRingTimer(state.confirmSecondsLeft),
            const SizedBox(height: 18),
            MyProgressButton(
              label: context.imComingBtn,
              icon: Icons.directions_walk_rounded,
              color: AppColors.orangeBtn,
              onPressed: () async {
                final res = await context.read<TicketCubit>().confirmArrival();
                if (res.state && context.mounted) {
                  context.read<HistoryCubit>().loadHistory();
                  Navigator.pushNamed(context, Routes.arrival);
                }
                return res;
              },
            ),
            const SizedBox(height: 10),
            Text(
              context.urgentWarningFooter,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SoftCard(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.history_toggle_off_rounded,
              color: AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.unexpectedDelayPrompt,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _confirmCedePlace(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                backgroundColor: AppColors.softBlue,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.cedePlaceBtn,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
