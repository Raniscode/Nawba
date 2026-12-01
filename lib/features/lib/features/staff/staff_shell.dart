import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'queue_dashboard_screen.dart';
import 'statistics_screen.dart';
import 'widgets/staff_header.dart';

class StaffShell extends StatefulWidget {
  const StaffShell({super.key});

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const StaffHeader(),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: const [
                  QueueDashboardScreen(),
                  StatisticsScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int newIndex) {
          setState(() {
            _index = newIndex;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: AppColors.softBlue,
        elevation: 3,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_outlined),
            selectedIcon: Icon(Icons.list, color: AppColors.primary),
            label: 'File',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: AppColors.primary),
            label: 'Statistiques',
          ),
        ],
      ),
    );
  }
}