import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/patient_bottom_nav.dart';
import '../../../clinics/presentation/screens/clinics_screen.dart';
import '../../../history/presentation/screens/history_screen.dart';
import '../../../ticket/presentation/screens/my_ticket_screen.dart';
import '../../logic/navigation_cubit.dart';

/// Patient home: 3 tabs kept alive in an [IndexedStack], driven by
/// [NavigationCubit] (0 clinics, 1 my ticket, 2 history).
class PatientShell extends StatelessWidget {
  const PatientShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<NavigationCubit, int>(
        builder: (context, index) => IndexedStack(
          index: index,
          children: const [ClinicsScreen(), MyTicketScreen(), HistoryScreen()],
        ),
      ),
      bottomNavigationBar: const PatientBottomNav(),
    );
  }
}
