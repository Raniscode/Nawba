import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/status_chip.dart';
import 'ticket_models.dart';
import 'ticket_service.dart';
import 'widgets/ticket_big_card.dart';
import 'widgets/ticket_empty_state.dart';
import 'widgets/ticket_ring_timer.dart';
import 'widgets/ticket_toast_banner.dart';
import 'widgets/ticket_travel_card.dart';

class MyTicketScreen extends StatelessWidget {
  const MyTicketScreen({super.key});

  Future<void> _confirmCancelDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Annuler votre ticket ?',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          content: const Text(
            'Votre place dans la file d’attente sera libérée immédiatement.',
            style: TextStyle(color: AppColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Non',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<TicketService>().cancelTicket();
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'Oui, annuler',
                style: TextStyle(
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<TicketService>();
    final ticket = s.ticket;

    if (ticket == null) {
      return const TicketEmptyState();
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar('Mon Ticket'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (s.toastMessage != null)
                      TicketToastBanner(
                        message: s.toastMessage!,
                        detail: s.toastDetail,
                        onDismiss: () =>
                            context.read<TicketService>().dismissToast(),
                      ),
                    _buildSyncStrip(context, ticket),
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          icon: Icon(Icons.check_circle_outline_rounded, size: 18),
                          label: Text('État Normal'),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          icon: Icon(Icons.warning_amber_rounded, size: 18),
                          label: Text('Alerte Urgente'),
                        ),
                      ],
                      selected: {s.urgentMode},
                      onSelectionChanged: (v) =>
                          context.read<TicketService>().setUrgentMode(v.first),
                    ),
                    const SizedBox(height: 16),
                    if (s.urgentMode)
                      ..._buildUrgentWidgets(context, s, ticket)
                    else
                      ..._buildNormalWidgets(context, s, ticket),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncStrip(BuildContext context, ActiveTicket ticket) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
              'Synchronisé • Mis à jour ${ticket.updatedAgo}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => context.read<TicketService>().refresh(),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Actualiser'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
    TicketService s,
    ActiveTicket ticket,
  ) {
    return [
      SoftCard(
        padding: const EdgeInsets.all(14),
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
                  const Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.teal,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Alger Centre',
                        style: TextStyle(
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
        leaveAt: s.leaveAt,
        onDecrement: () => context.read<TicketService>().adjustTravel(-5),
        onIncrement: () => context.read<TicketService>().adjustTravel(5),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                context.read<TicketService>().refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ticket mis à jour')),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.primary),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Mettre à jour',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _confirmCancelDialog(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.red),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Annuler le ticket',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      const InfoBanner(
        icon: Icons.menu_book,
        title: 'Pensez à apporter le carnet de santé',
        body:
            'Présentez votre carnet de santé et vos derniers bilans au secrétariat lors de votre appel.',
        tone: 'blue',
      ),
    ];
  }

  List<Widget> _buildUrgentWidgets(
    BuildContext context,
    TicketService s,
    ActiveTicket ticket,
  ) {
    return [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.amberSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.amber.withValues(alpha: 0.45)),
        ),
        child: Row(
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
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'URGENCE • Votre tour approche',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.amber,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Plus que 3 patients avant vous. Confirmez que vous venez !',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Merci de confirmer votre arrivée pour garder votre place.',
                    style: TextStyle(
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
      ),
      const SizedBox(height: 14),
      SoftCard(
        padding: const EdgeInsets.all(18),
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
                const StatusChip('3 patients restants', tone: 'amber'),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'VOTRE TICKET',
              style: TextStyle(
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
              'Actuellement en salle de soins : A-${ticket.nowServing}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            TicketRingTimer(s.confirmSecondsLeft),
            const SizedBox(height: 18),
            PrimaryButton(
              'Je viens (Confirmer mon arrivée)',
              icon: Icons.directions_walk_rounded,
              color: AppColors.orangeBtn,
              onPressed: () {
                context.read<TicketService>().confirmArrival();
                Navigator.pushNamed(context, Routes.arrival);
              },
            ),
            const SizedBox(height: 10),
            const Text(
              'Sans confirmation, votre ticket sera reculé de 5 places',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const Icon(
              Icons.history_toggle_off_rounded,
              color: AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Un imprévu sur la route ?',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
            OutlinedButton(
              onPressed: () => context.read<TicketService>().cedePlace(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                backgroundColor: AppColors.softBlue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Céder ma place (+10 min)',
                textAlign: TextAlign.center,
                style: TextStyle(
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