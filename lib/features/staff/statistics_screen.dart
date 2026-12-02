import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/soft_card.dart';
import 'staff_mock.dart';
import 'staff_models.dart';
import 'widgets/staff_kpi_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _selectedPeriod = '7 derniers jours';

  StaffStatsDataset get _dataset =>
      StaffMock.statsDatasets[_selectedPeriod] ?? StaffMock.statsSevenDays;

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _dataset;
    final bars = data.hourlyBars;
    final peak = data.peakPatients;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHeader(),
        const SizedBox(height: 14),
        _buildFilterRow(),
        const SizedBox(height: 16),
        _buildKpiGrid(data),
        const SizedBox(height: 16),
        _buildBarChartCard(bars, peak),
        const SizedBox(height: 16),
        _buildAdoptionCard(data.adoptionRate),
        const SizedBox(height: 16),
        _buildDoctorRow(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Statistiques & Performance',
                style: TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Cabinet Dr Benali',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () => _showSnack('Export généré'),
          icon: const Icon(
            Icons.download_outlined,
            size: 16,
            color: AppColors.navy,
          ),
          label: const Text(
            'CSV',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFD5DFEE)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            minimumSize: const Size(0, 36),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE3E9F7)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedPeriod,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.navy,
                  size: 20,
                ),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
                items: StaffMock.statsDatasets.keys.map((String period) {
                  return DropdownMenuItem<String>(
                    value: period,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            period,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedPeriod = newValue;
                    });
                  }
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.tealSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.circle,
                size: 8,
                color: AppColors.teal,
              ),
              SizedBox(width: 6),
              Text(
                'Triage synchro',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiGrid(StaffStatsDataset data) {
    final patientsParts = data.patientsDelta.split(' ');
    final patientsPrimaryDelta = patientsParts.first;
    final patientsNote = patientsParts.length > 1
        ? patientsParts.sublist(1).join(' ')
        : null;

    final absenceParts = data.absenceDelta.split(' ');
    final absencePrimaryDelta = absenceParts.first;
    final absenceNote =
        absenceParts.length > 1 ? absenceParts.sublist(1).join(' ') : null;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StaffKpiCard(
                label: 'Patients reçus',
                value: '${data.patientsCount}',
                icon: Icons.groups_outlined,
                iconColor: AppColors.primary,
                iconBgColor: AppColors.softBlue,
                deltaText: patientsPrimaryDelta,
                secondaryNote: patientsNote,
                deltaColor: AppColors.teal,
                deltaBgColor: AppColors.tealSoft,
                deltaIcon: Icons.north_east,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StaffKpiCard(
                label: 'Attente moy.',
                value: '${data.avgWaitMinutes}',
                unit: 'min',
                icon: Icons.hourglass_bottom_outlined,
                iconColor: AppColors.teal,
                iconBgColor: AppColors.tealSoft,
                deltaText: data.avgWaitDelta,
                secondaryNote: data.avgWaitNote,
                deltaColor: AppColors.teal,
                deltaBgColor: AppColors.tealSoft,
                deltaIcon: Icons.south_east,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StaffKpiCard(
                label: 'Durée consult.',
                value: data.consultDuration.replaceAll(' min', ''),
                unit: 'min',
                icon: Icons.medical_services_outlined,
                iconColor: AppColors.primary,
                iconBgColor: AppColors.softBlue,
                deltaText: data.consultDurationNote,
                deltaColor: AppColors.primary,
                deltaBgColor: AppColors.softBlue,
                deltaIcon: Icons.check_circle_outline,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StaffKpiCard(
                label: "Taux d'absence",
                value: data.absenceRate,
                icon: Icons.person_off_outlined,
                iconColor: AppColors.muted,
                iconBgColor: const Color(0xFFEEF2F6),
                deltaText: absencePrimaryDelta,
                secondaryNote: absenceNote,
                deltaColor: AppColors.teal,
                deltaBgColor: AppColors.tealSoft,
                deltaIcon: Icons.south_east,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBarChartCard(List<int> bars, int peak) {
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Flux de patients par heure',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Distribution moyenne (08h00 - 18h00)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Temps réel',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.trending_up,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  'Pic : $peak patient${peak > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: 10,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.navy,
                    tooltipBorderRadius: BorderRadius.circular(8),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final hour = (8 + group.x).toString().padLeft(2, '0');
                      final count = rod.toY.toInt();
                      return BarTooltipItem(
                        '${hour}h : $count patient${count > 1 ? 's' : ''}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= bars.length) {
                          return const SizedBox.shrink();
                        }
                        final isPeak = bars[idx] == peak && peak > 0;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${(8 + idx).toString().padLeft(2, '0')}h',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  isPeak ? FontWeight.w800 : FontWeight.w600,
                              color: isPeak
                                  ? AppColors.primary
                                  : AppColors.muted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (int i = 0; i < bars.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: bars[i].toDouble(),
                          width: 14,
                          color: (bars[i] == peak && peak > 0)
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.55),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                            bottom: Radius.circular(4),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 10,
                            color: AppColors.bg,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE3E9F7)),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 15,
                color: AppColors.muted,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pause méridienne respectée (12h30 - 13h30).',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdoptionCard(int adoptionRate) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.teal.withOpacity(0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lightbulb_outline,
              color: AppColors.teal,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Adoption numérique élevée',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: AppColors.navy,
                    ),
                    children: [
                      TextSpan(
                        text: '$adoptionRate% des patients',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.teal,
                        ),
                      ),
                      const TextSpan(
                        text:
                            " ont utilisé l'application Nawba pour suivre leur file à distance cette semaine.",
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
  }

  Widget _buildDoctorRow() {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showSnack('Bientôt disponible'),
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.softBlue,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                'DB',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr. Samy Benali',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: AppColors.teal,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Consultations achevées à 17h15',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: AppColors.muted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
