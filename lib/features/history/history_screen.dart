import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/status_chip.dart';
import 'visit_mock.dart';
import 'visit_record.dart';
import 'widgets/history_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedFilter = 0; // 0 = Tous, 1 = Ce mois, 2 = Cette année

  List<VisitRecord> get _filteredRecords {
    if (_selectedFilter == 1) {
      return VisitMock.all.where((r) => r.inThisMonth).toList();
    }
    return VisitMock.all;
  }

  @override
  Widget build(BuildContext context) {
    final records = _filteredRecords;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar('Historique'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Historique de vos visites',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Suivi chronologique de vos passages en cabinet',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const StatusChip('3 ce mois', tone: 'teal'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment<int>(value: 0, label: Text('Tous')),
                      ButtonSegment<int>(value: 1, label: Text('Ce mois')),
                      ButtonSegment<int>(value: 2, label: Text('Cette année')),
                    ],
                    selected: {_selectedFilter},
                    onSelectionChanged: (v) =>
                        setState(() => _selectedFilter = v.first),
                  ),
                  const SizedBox(height: 16),
                  for (final record in records) ...[
                    HistoryCard(record: record),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 4),
                  const SoftCard(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Protection et confidentialité médicale',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Nawba ne stocke aucune information médicale. Seuls vos tickets et horaires sont conservés.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}