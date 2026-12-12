import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../data/logic/staff_queue_cubit.dart';
import '../../logic/staff_queue_state.dart';
import 'queue_dashboard_screen.dart';
import 'statistics_screen.dart';

class StaffShell extends StatefulWidget {
  const StaffShell({super.key});

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => StaffQueueCubit(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              const Icon(Icons.local_hospital_rounded, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.staffPortalTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            BlocBuilder<StaffQueueCubit, StaffQueueState>(
              builder: (context, state) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.isOffline ? Icons.cloud_off : Icons.cloud_done,
                      size: 18,
                      color: state.isOffline
                          ? Colors.amberAccent
                          : Colors.greenAccent,
                    ),
                    Switch.adaptive(
                      value: state.isOffline,
                      activeColor: Colors.amberAccent,
                      onChanged: (val) {
                        context.read<StaffQueueCubit>().toggleOfflineMode(val);
                      },
                    ),
                  ],
                );
              },
            ),
            PopupMenuButton<String>(
              icon: const CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, size: 18, color: Colors.white),
              ),
              onSelected: (value) {
                if (value == 'exit') {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    Routes.login,
                    (route) => false,
                  );
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'exit',
                  child: Row(
                    children: [
                      const Icon(Icons.logout, color: AppColors.red, size: 20),
                      const SizedBox(width: 10),
                      Text(l10n.exitStaffMode),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: const [QueueDashboardScreen(), StatisticsScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.teal.withOpacity(0.15),
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.people_alt_outlined),
              selectedIcon: const Icon(Icons.people_alt, color: AppColors.teal),
              label: l10n.staffQueueTab,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart, color: AppColors.teal),
              label: l10n.staffStatsTab,
            ),
          ],
        ),
      ),
    );
  }
}
