import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../ticket/presentation/ticket_l10n_ext.dart';
import '../../data/models/visit_record.dart';
import '../../logic/history_cubit.dart';
import '../../logic/history_state.dart';
import '../widgets/history_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedFilter = 0; // 0 = Tous, 1 = Ce mois, 2 = Cette année

  @override
  void initState() {
    super.initState();
    context.read<HistoryCubit>().loadHistory();
  }

  List<VisitRecord> _applyFilter(List<VisitRecord> visits) {
    if (_selectedFilter == 1) {
      return visits.where((r) => r.inThisMonth).toList();
    }
    return visits;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(context.historyTitle),
            Expanded(
              child: BlocBuilder<HistoryCubit, HistoryState>(
                builder: (context, state) {
                  if (state is HistoryLoading || state is HistoryInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is HistoryError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(24),
                        child: Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.red),
                        ),
                      ),
                    );
                  }

                  final allVisits = state is HistoryLoaded
                      ? state.visits
                      : <VisitRecord>[];
                  final thisMonthCount = allVisits
                      .where((r) => r.inThisMonth)
                      .length;
                  final records = _applyFilter(allVisits);

                  return RefreshIndicator(
                    onRefresh: () => context.read<HistoryCubit>().loadHistory(),
                    child: ListView(
                      padding: const EdgeInsetsDirectional.all(16),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.historyHeader,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navy,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.historySubheader,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            StatusChip(
                              context.visitsThisMonthChip(thisMonthCount),
                              tone: 'teal',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<int>(
                          segments: [
                            ButtonSegment<int>(
                              value: 0,
                              label: Text(context.filterAll),
                            ),
                            ButtonSegment<int>(
                              value: 1,
                              label: Text(context.filterThisMonth),
                            ),
                            ButtonSegment<int>(
                              value: 2,
                              label: Text(context.filterThisYear),
                            ),
                          ],
                          selected: {_selectedFilter},
                          onSelectionChanged: (v) =>
                              setState(() => _selectedFilter = v.first),
                        ),
                        const SizedBox(height: 16),
                        if (records.isEmpty)
                          SoftCard(
                            padding: const EdgeInsetsDirectional.all(24),
                            child: Center(
                              child: Text(
                                context.noHistoryVisits,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          )
                        else
                          for (final record in records) ...[
                            HistoryCard(record: record),
                            const SizedBox(height: 12),
                          ],
                        const SizedBox(height: 4),
                        SoftCard(
                          padding: const EdgeInsetsDirectional.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.privacyTitle,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      context.privacyBody,
                                      style: const TextStyle(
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
