import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../core/constants/app_constants.dart';
import '../data/models/clinic.dart';
import '../data/repositories/clinics_repo.dart';
import 'clinic_query.dart';
import 'clinics_state.dart';

/// Loads clinics (Supabase -> sqflite cache) and holds the list filters.
class ClinicsCubit extends Cubit<ClinicsState> {
  ClinicsCubit() : super(const ClinicsState());

  final ClinicsRepo _repo = GetIt.I<ClinicsRepo>();

  Future<void> loadClinics() async {
    emit(state.copyWith(status: ClinicsStatus.loading));
    try {
      final result = await _repo.fetchClinics();
      emit(
        state.copyWith(
          status: ClinicsStatus.loaded,
          allClinics: result.clinics,
          source: result.source,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: ClinicsStatus.error, errorMessage: e.toString()),
      );
    }
  }

  void setSearchQuery(String q) => emit(state.copyWith(query: q));

  void setCategory(String cat) => emit(state.copyWith(selectedCategory: cat));

  void applyFilters({required bool onlyOpen, required String sortBy}) {
    emit(
      state.copyWith(onlyOpen: onlyOpen, sortBy: ClinicSort.parse(sortBy).name),
    );
  }

  /// Clears search, category and filters.
  void resetFilters() {
    emit(
      state.copyWith(
        query: '',
        selectedCategory: ClinicQuery.allCategories,
        onlyOpen: false,
        sortBy: ClinicSort.nearest.name,
      ),
    );
  }

  /// Clinic for a QR payload: `clinic_benali` or `nawba://clinic/clinic_benali`.
  Clinic? findByQr(String raw) {
    final value = raw.trim();
    final id = value.startsWith(AppConstants.clinicQrPrefix)
        ? value.substring(AppConstants.clinicQrPrefix.length)
        : value;
    for (final c in state.allClinics) {
      if (c.id == id) return c;
    }
    return null;
  }
}
