import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/status_chip.dart';
import 'staff_queue_service.dart';
import 'widgets/staff_current_card.dart';
import 'widgets/staff_offline_banner.dart';
import 'widgets/staff_queue_row.dart';
import 'widgets/staff_walkin_sheet.dart';

class QueueDashboardScreen extends StatefulWidget {
  const QueueDashboardScreen({super.key});

  @override
  State<QueueDashboardScreen> createState() => _QueueDashboardScreenState();
}

class _QueueDashboardScreenState extends State<QueueDashboardScreen> {
  String _selectedDoctor = 'Dr Youcef Benali';

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _confirmCloseQueue() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fermer la file ?'),
        content: const Text(
          'Aucun nouveau patient ne pourra prendre de ticket en ligne.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Fermer la file'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final msg = context.read<StaffQueueService>().closeQueue();
      _showSnack(msg);
    }
  }

  void _openWalkInSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const StaffWalkInSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<StaffQueueService>();

    String statusLabel;
    String statusTone;
    if (!service.isOpen) {
      statusLabel = 'Fermée';
      statusTone = 'grey';
    } else if (service.isPaused) {
      statusLabel = 'En pause';
      statusTone = 'amber';
    } else {
      statusLabel = 'Ouverte';
      statusTone = 'teal';
    }

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
          children: [
            _buildDoctorHeader(service, statusLabel, statusTone),
            const SizedBox(height: 14),
            const StaffOfflineBanner(),
            const StaffCurrentCard(),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text(
                  "File d'attente active",
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(
                  label: '${service.waitingCount}',
                  tone: 'blue',
                ),
                const Spacer(),
                const Icon(
                  Icons.swap_vert,
                  size: 16,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                Text(
                  'Est. ~${service.lastEst} min',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final ticket in service.queue) StaffQueueRow(ticket: ticket),
            const SizedBox(height: 6),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  _showSnack('Dernier ticket réimprimé');
                },
                icon: const Icon(
                  Icons.print_outlined,
                  size: 16,
                  color: AppColors.muted,
                ),
                label: const Text(
                  'Réimprimer le dernier ticket',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: _openWalkInSheet,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            icon: const Icon(Icons.person_add),
            label: const Text(
              '+ Sans RDV',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorHeader(
    StaffQueueService service,
    String statusLabel,
    String statusTone,
  ) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.softBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.medical_services_outlined,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                onSelected: (doc) {
                  setState(() {
                    _selectedDoctor = doc;
                  });
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'Dr Youcef Benali',
                    child: Text('Dr Youcef Benali'),
                  ),
                  PopupMenuItem(
                    value: 'Dr Meriem Saidi',
                    child: Text('Dr Meriem Saidi'),
                  ),
                ],
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        _selectedDoctor,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.navy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Text(
                    'Pédiatrie • ',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                    ),
                  ),
                  StatusChip(
                    label: '● $statusLabel',
                    tone: statusTone,
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE3E9F7)),
          ),
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.navy, size: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (value) {
              if (value == 'pause') {
                final msg = context.read<StaffQueueService>().togglePause();
                _showSnack(msg);
              } else if (value == 'close') {
                _confirmCloseQueue();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'pause',
                child: Row(
                  children: [
                    Icon(
                      service.isPaused ? Icons.play_arrow : Icons.pause,
                      size: 18,
                      color: AppColors.navy,
                    ),
                    const SizedBox(width: 8),
                    Text(service.isPaused ? 'Reprendre' : 'Mettre en pause'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'close',
                enabled: service.isOpen,
                child: const Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 18,
                      color: AppColors.red,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Fermer la file',
                      style: TextStyle(color: AppColors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}