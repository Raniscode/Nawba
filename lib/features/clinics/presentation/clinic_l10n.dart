import '../../../l10n/app_localizations.dart';
import '../logic/clinic_query.dart';

/// Display labels for clinic data values (data stays in French).
extension ClinicL10n on AppLocalizations {
  String categoryLabel(String category) {
    switch (category) {
      case ClinicQuery.allCategories:
        return categoryAll;
      case 'Pédiatrie':
        return categoryPediatrics;
      case 'Cardiologie':
        return categoryCardiology;
      case 'Laboratoire':
        return categoryLab;
      case 'Imagerie':
        return categoryImaging;
      default:
        return category;
    }
  }

  String sortLabel(ClinicSort sort) {
    switch (sort) {
      case ClinicSort.nearest:
        return sortNearest;
      case ClinicSort.leastWait:
        return sortLeastWait;
      case ClinicSort.topRated:
        return sortTopRated;
    }
  }
}
