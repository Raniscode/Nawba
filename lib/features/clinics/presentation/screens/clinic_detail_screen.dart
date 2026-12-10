import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/return_result.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/my_progress_button.dart';
import '../../../../core/widgets/my_snack_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/logic/navigation_cubit.dart';
import '../../../ticket/logic/ticket_cubit.dart';
import '../../data/models/clinic.dart';
import '../../data/models/clinic_mock.dart';
import '../widgets/clinic_card.dart';

/// Clinic details + live queue + "Prendre un ticket" (Stitch frame 4).
/// Receives a [Clinic] as route argument (falls back to [ClinicMock.benali]).
class ClinicDetailScreen extends StatelessWidget {
  const ClinicDetailScreen({super.key});

  static const _pagePadding = 16.0;
  static const _gap = 14.0;

  /// Takes the ticket through [TicketCubit], then shows "Mon ticket".
  /// Uses [screenContext] (not the sheet's) so it stays valid while popping.
  Future<ReturnResult> _takeTicket(
    BuildContext screenContext,
    Clinic clinic,
  ) async {
    final res = await screenContext.read<TicketCubit>().takeTicket(
      clinicId: clinic.id,
      clinicName: clinic.name,
      specialty: clinic.specialty,
    );
    if (res.state && screenContext.mounted) {
      MySnackBar.show(screenContext, res);
      screenContext.read<NavigationCubit>().setTab(1);
      Navigator.popUntil(screenContext, ModalRoute.withName(Routes.home));
      // Already shown above: the sheet's button is gone by now.
      return const ReturnResult(state: true, message: '');
    }
    return res;
  }

  Future<void> _openConfirmSheet(BuildContext screenContext, Clinic clinic) {
    final l10n = AppLocalizations.of(screenContext)!;
    return showModalBottomSheet<void>(
      context: screenContext,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          20,
          4,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              clinic.name,
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.yourNumber(clinic.nextTicket),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.sheetQueueSummary(clinic.waiting, clinic.eta),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            MyProgressButton(
              label: l10n.confirmBtn,
              icon: Icons.check,
              onPressed: () => _takeTicket(screenContext, clinic),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: Text(l10n.cancelBtn),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final args = ModalRoute.of(context)?.settings.arguments;
    final clinic = args is Clinic ? args : ClinicMock.benali;
    final paused = clinic.isPaused;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              clinic: clinic,
              onBookmark: () => MySnackBar.show(
                context,
                ReturnResult(state: true, message: l10n.bookmarkSaved),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(_pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clinic.specialty.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    clinic.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (clinic.doctor.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      clinic.doctor,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: _gap),
                  SoftCard(
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          text: clinic.address,
                        ),
                        if (clinic.hours.isNotEmpty) ...[
                          const Divider(height: 20, color: AppColors.border),
                          _InfoRow(icon: Icons.schedule, text: clinic.hours),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.liveQueueTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: l10n.inConsultation,
                            value: '#${clinic.nowServing}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: l10n.waitingTile,
                            value: '${clinic.waiting}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: l10n.estimatedWait,
                            value: clinic.eta.replaceAll('~', ''),
                            caption: l10n.estimatedArrival(
                              clinic.estimatedArrival,
                            ),
                            highlight: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        _KeyValue(
                          label: l10n.nextTicketIssued,
                          value: l10n.ticketNumberLabel(clinic.nextTicket),
                        ),
                        const Divider(height: 18, color: AppColors.border),
                        _KeyValue(
                          label: l10n.averagePace,
                          value: l10n.pacePerPatient(clinic.pace),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: _gap),
                  InfoBanner(
                    icon: Icons.child_friendly_outlined,
                    title: l10n.parentsNoticeTitle,
                    body: l10n.parentsNoticeBody,
                    tone: 'blue',
                  ),
                  const SizedBox(height: 10),
                  InfoBanner(
                    icon: Icons.confirmation_number_outlined,
                    title: l10n.oneTicketTitle,
                    body: l10n.oneTicketBody,
                    tone: 'amber',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                paused
                    ? l10n.queuePaused
                    : l10n.takeTicketBtn(clinic.nextTicket),
                icon: paused ? Icons.pause_circle_outline : null,
                onPressed: paused
                    ? null
                    : () => _openConfirmSheet(context, clinic),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.freeNotice,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.clinic, required this.onBookmark, this.onShare});

  final Clinic clinic;
  final VoidCallback onBookmark;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paused = clinic.isPaused;
    return Container(
      height: 190,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.primary, AppColors.navy],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Center(
              child: Icon(
                ClinicCard.iconFor(clinic.category),
                size: 72,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            PositionedDirectional(
              start: 8,
              top: 4,
              child: _RoundIcon(
                icon: const BackButtonIcon(),
                tooltip: l10n.backTooltip,
                onTap: () => Navigator.maybePop(context),
              ),
            ),
            PositionedDirectional(
              end: 8,
              top: 4,
              child: Row(
                children: [
                  if (onShare != null) ...[
                    _RoundIcon(
                      icon: const Icon(Icons.ios_share),
                      tooltip: l10n.shareTooltip,
                      onTap: onShare!,
                    ),
                    const SizedBox(width: 8),
                  ],
                  _RoundIcon(
                    icon: const Icon(Icons.bookmark_border),
                    tooltip: l10n.bookmarkTooltip,
                    onTap: onBookmark,
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 16,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: paused ? AppColors.amberSoft : AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  paused ? l10n.queuePaused : l10n.counterOpen,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: paused ? AppColors.amberDark : AppColors.teal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        iconSize: 20,
        color: AppColors.navy,
        icon: icon,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.caption,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? caption;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight ? AppColors.softBlue : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? AppColors.softBlue : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: highlight ? AppColors.primary : AppColors.navy,
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}
