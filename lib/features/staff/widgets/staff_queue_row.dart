import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../staff_models.dart';
import '../staff_queue_service.dart';

class StaffQueueRow extends StatelessWidget {
  final StaffTicket ticket;

  const StaffQueueRow({
    super.key,
    required this.ticket,
  });

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  (String, String) _statusMapping(TicketStatus status) {
    switch (status) {
      case TicketStatus.confirmed:
        return ('Confirmé', 'teal');
      case TicketStatus.alerted:
        return ('Alerté (-3 pl.)', 'amber');
      case TicketStatus.inRoom:
        return ('En salle', 'blue');
      case TicketStatus.waiting:
        return ('En attente', 'grey');
      case TicketStatus.absent:
        return ('Absent', 'red');
      case TicketStatus.alertExpired:
        return ('Alerte expirée', 'red');
      case TicketStatus.noSmartphone:
        return ('Guichet', 'grey');
      case TicketStatus.urgent:
        return ('Urgence', 'red');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ticket.status == TicketStatus.urgent) {
      return _buildUrgentRow(context);
    }
    return _buildNormalRow(context);
  }

  Widget _buildUrgentRow(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.redSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.red.withOpacity(0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ticket.number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.ageLabel != null
                          ? '${ticket.name} (${ticket.ageLabel})'
                          : ticket.name,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ticket.reason,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.red,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '✱ Urgence',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  final msg = context
                      .read<StaffQueueService>()
                      .swapWithNext(ticket.number);
                  _showSnack(context, msg);
                },
                icon: const Icon(Icons.swap_vert, size: 16),
                label: const Text(
                  'Intervertir',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFD5DFEE)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  final msg =
                      context.read<StaffQueueService>().callDirect(ticket.number);
                  _showSnack(context, msg);
                },
                icon: const Icon(Icons.priority_high, size: 15),
                label: const Text(
                  'Appeler direct',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNormalRow(BuildContext context) {
    final (statusLabel, statusTone) = _statusMapping(ticket.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.softBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        ticket.number,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      if (ticket.isPriority) ...[
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.star,
                          size: 12,
                          color: AppColors.amber,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.ageLabel != null
                            ? '${ticket.name} (${ticket.ageLabel})'
                            : ticket.name,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ticket.reason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(label: statusLabel, tone: statusTone),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 14,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                Text(
                  '~${ticket.estMinutes} min',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    final msg = context
                        .read<StaffQueueService>()
                        .markAbsent(ticket.number);
                    _showSnack(context, msg);
                  },
                  icon: Icon(
                    Icons.person_off_outlined,
                    size: 15,
                    color: ticket.status == TicketStatus.absent
                        ? AppColors.red
                        : AppColors.muted,
                  ),
                  label: Text(
                    'Absent',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ticket.status == TicketStatus.absent
                          ? AppColors.red
                          : AppColors.muted,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  decoration: BoxDecoration(
                    color: ticket.isPriority
                        ? AppColors.amberSoft
                        : AppColors.softBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextButton.icon(
                    onPressed: () {
                      final msg = context
                          .read<StaffQueueService>()
                          .togglePriority(ticket.number);
                      _showSnack(context, msg);
                    },
                    icon: Icon(
                      Icons.keyboard_double_arrow_up,
                      size: 15,
                      color: ticket.isPriority
                          ? const Color(0xFFB45309)
                          : AppColors.primary,
                    ),
                    label: Text(
                      'Priorité',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ticket.isPriority
                            ? const Color(0xFFB45309)
                            : AppColors.primary,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      minimumSize: const Size(0, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}