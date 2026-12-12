import 'package:equatable/equatable.dart';

import '../data/models/clinic.dart';
import '../data/repositories/clinics_repo.dart';
import 'clinic_query.dart';

enum ClinicsStatus { initial, loading, loaded, error }

/// Clinics list + the user's search / category / filter choices.
class ClinicsState extends Equatable {
  const ClinicsState({
    this.status = ClinicsStatus.initial,
    this.allClinics = const [],
    this.query = '',
    this.selectedCategory = ClinicQuery.allCategories,
    this.onlyOpen = false,
    this.sortBy = 'nearest',
    this.source,
    this.errorMessage,
  });

  final ClinicsStatus status;
  final List<Clinic> allClinics;
  final String query;
  final String selectedCategory;
  final bool onlyOpen;

  /// `ClinicSort.name`: nearest | leastWait | topRated.
  final String sortBy;
  final ClinicsSource? source;
  final String? errorMessage;

  /// Clinics after search, category, "open now" and sort.
  List<Clinic> get visibleClinics => ClinicQuery.apply(
    allClinics,
    query: query,
    category: selectedCategory,
    onlyOpen: onlyOpen,
    sort: ClinicSort.parse(sortBy),
  );

  /// Drives the indicator dot on the filter button.
  bool get hasActiveFilter => onlyOpen || sortBy != ClinicSort.nearest.name;

  ClinicsState copyWith({
    ClinicsStatus? status,
    List<Clinic>? allClinics,
    String? query,
    String? selectedCategory,
    bool? onlyOpen,
    String? sortBy,
    ClinicsSource? source,
    String? errorMessage,
  }) {
    return ClinicsState(
      status: status ?? this.status,
      allClinics: allClinics ?? this.allClinics,
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      onlyOpen: onlyOpen ?? this.onlyOpen,
      sortBy: sortBy ?? this.sortBy,
      source: source ?? this.source,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allClinics,
    query,
    selectedCategory,
    onlyOpen,
    sortBy,
    source,
    errorMessage,
  ];
}
