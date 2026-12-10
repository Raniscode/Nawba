import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../data/logic/staff_queue_cubit.dart';
import '../../logic/staff_queue_state.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  static const int _baseServed = 18;
  static const int _baseWalkIns = 5;
  static const int _baseAbsent = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<StaffQueueCubit, StaffQueueState>(
      builder: (context, state) {
        final totalServed = _baseServed + state.servedTodayCount;
        final totalWaiting = state.waitingList.length;
        final totalWalkIns = _baseWalkIns + state.walkInCount;
        final totalAbsent = _baseAbsent + state.absentCount;

        return ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 32),
          children: [
            Text(
              l10n.dailyStatsTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                _KpiCard(
                  title: l10n.servedPatientsKpi,
                  value: '$totalServed',
                  icon: Icons.check_circle_outline,
                  color: AppColors.teal,
                ),
                _KpiCard(
                  title: l10n.waitingPatientsKpi,
                  value: '$totalWaiting',
                  icon: Icons.hourglass_bottom_rounded,
                  color: AppColors.navy,
                ),
                _KpiCard(
                  title: l10n.walkInPatientsKpi,
                  value: '$totalWalkIns',
                  icon: Icons.directions_walk_rounded,
                  color: Colors.indigo,
                ),
                _KpiCard(
                  title: l10n.absentPatientsKpi,
                  value: '$totalAbsent',
                  icon: Icons.person_off_outlined,
                  color: AppColors.red,
                ),
              ],
            ),
            const SizedBox(height: 20),
            SoftCard(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.hourlyFlowChartTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 210,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (6 + state.servedTodayCount + 2).toDouble(),
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const hours = [
                                    '09h',
                                    '10h',
                                    '11h',
                                    '12h',
                                    '14h',
                                    '15h',
                                  ];
                                  final i = value.toInt();
                                  if (i < 0 || i >= hours.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      hours[i],
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 2,
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            _makeBar(0, 3, AppColors.navy.withOpacity(0.45)),
                            _makeBar(1, 5, AppColors.navy.withOpacity(0.45)),
                            _makeBar(2, 4, AppColors.navy.withOpacity(0.45)),
                            _makeBar(3, 2, AppColors.navy.withOpacity(0.45)),
                            _makeBar(4, 4, AppColors.navy.withOpacity(0.45)),
                            // Current live hour bar updates dynamically with servedTodayCount
                            _makeBar(
                              5,
                              (2 + state.servedTodayCount).toDouble(),
                              AppColors.teal,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  BarChartGroupData _makeBar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 18,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 22),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
