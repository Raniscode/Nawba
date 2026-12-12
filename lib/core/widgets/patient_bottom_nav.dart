import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/home/logic/navigation_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Bottom navigation of the patient shell, bound to [NavigationCubit].
class PatientBottomNav extends StatelessWidget {
  const PatientBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, index) => NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.read<NavigationCubit>().setTab(i),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.softBlue,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_hospital_outlined),
            selectedIcon: const Icon(
              Icons.local_hospital,
              color: AppColors.primary,
            ),
            label: l10n.navClinics,
          ),
          NavigationDestination(
            icon: const Badge(
              smallSize: 8,
              backgroundColor: AppColors.teal,
              child: Icon(Icons.confirmation_number_outlined),
            ),
            selectedIcon: const Badge(
              smallSize: 8,
              backgroundColor: AppColors.teal,
              child: Icon(Icons.confirmation_number, color: AppColors.primary),
            ),
            label: l10n.navMyTicket,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history, color: AppColors.primary),
            label: l10n.navHistory,
          ),
        ],
      ),
    );
  }
}
