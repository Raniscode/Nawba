import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/app_state.dart';
import '../../core/widgets/patient_bottom_nav.dart';
import '../clinics/clinics_screen.dart';
import '../history/history_screen.dart';
import '../ticket/my_ticket_screen.dart';

/// Patient home: 3 tabs kept alive in an [IndexedStack], driven by
/// [AppState.tabIndex] (0 clinics, 1 my ticket, 2 history).
class PatientShell extends StatelessWidget {
  const PatientShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: context.watch<AppState>().tabIndex,
        children: const [ClinicsScreen(), MyTicketScreen(), HistoryScreen()],
      ),
      bottomNavigationBar: const PatientBottomNav(),
    );
  }
}
