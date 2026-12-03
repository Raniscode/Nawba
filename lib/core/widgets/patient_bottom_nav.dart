import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Bottom navigation of the patient shell, bound to [AppState.tabIndex].
class PatientBottomNav extends StatelessWidget {
  const PatientBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final index = context.watch<AppState>().tabIndex;
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (i) => context.read<AppState>().setTab(i),
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.softBlue,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.local_hospital_outlined),
          selectedIcon: Icon(Icons.local_hospital, color: AppColors.primary),
          label: 'Cliniques',
        ),
        NavigationDestination(
          icon: Badge(
            smallSize: 8,
            backgroundColor: AppColors.teal,
            child: Icon(Icons.confirmation_number_outlined),
          ),
          selectedIcon: Badge(
            smallSize: 8,
            backgroundColor: AppColors.teal,
            child: Icon(Icons.confirmation_number, color: AppColors.primary),
          ),
          label: 'Mon ticket',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history, color: AppColors.primary),
          label: 'Historique',
        ),
      ],
    );
  }
}
