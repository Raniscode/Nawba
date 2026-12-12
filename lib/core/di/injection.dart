import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repo.dart';
import '../../features/auth/logic/auth_cubit.dart';
import '../../features/clinics/data/repositories/clinics_repo.dart';
import '../../features/clinics/logic/clinics_cubit.dart';
import '../../features/history/data/repositories/history_repo.dart';
import '../../features/history/logic/history_cubit.dart';
import '../../features/home/logic/navigation_cubit.dart';
import '../../features/staff/data/repositories/staff_queue_repo.dart';
import '../../features/ticket/data/repositories/ticket_repo.dart';
import '../../features/ticket/logic/ticket_cubit.dart';
import '../services/locale_cubit.dart';

// Dependency wiring, kept out of main.dart so tests can build the same
// providers without booting Firebase/Supabase.

/// Registers every repository once in GetIt (lazy singletons).
void registerDependencies() {
  final getIt = GetIt.I;
  void lazy<T extends Object>(T Function() factory) {
    if (!getIt.isRegistered<T>()) getIt.registerLazySingleton<T>(factory);
  }

  lazy<AuthRepo>(() => AuthRepoImpl());
  lazy<ClinicsRepo>(() => ClinicsRepoImpl());
  lazy<TicketRepo>(() => TicketRepoImpl());
  lazy<HistoryRepo>(() => HistoryRepoImpl());
  lazy<StaffQueueRepo>(() => StaffQueueRepoImpl());
}

/// Global cubits, above MaterialApp. StaffQueueCubit is provided by
/// P3's StaffShell itself (it only lives while the staff screens are open).
List<BlocProvider> appBlocProviders() => [
  BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
  BlocProvider<NavigationCubit>(create: (_) => NavigationCubit()),
  BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
  BlocProvider<ClinicsCubit>(create: (_) => ClinicsCubit()..loadClinics()),
  BlocProvider<TicketCubit>(create: (_) => TicketCubit()..loadActiveTicket()),
  BlocProvider<HistoryCubit>(create: (_) => HistoryCubit()..loadHistory()),
];
