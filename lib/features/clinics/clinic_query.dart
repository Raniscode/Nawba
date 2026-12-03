import 'clinic.dart';

/// Sort orders offered by the filter sheet.
enum ClinicSort {
  nearest('Plus proche'),
  leastWait('Moins d\'attente'),
  topRated('Mieux noté');

  const ClinicSort(this.label);
  final String label;
}

/// Values chosen in the filter sheet.
class ClinicFilter {
  const ClinicFilter({this.openNow = false, this.sort = ClinicSort.nearest});

  final bool openNow;
  final ClinicSort sort;

  /// True when it differs from the default (drives the indicator dot).
  bool get isActive => openNow || sort != ClinicSort.nearest;
}

/// Pure search / filter helpers for the clinics list.
class ClinicQuery {
  ClinicQuery._();

  static const allCategories = 'Tous';
  static const categories = [
    allCategories,
    'Pédiatrie',
    'Cardiologie',
    'Laboratoire',
    'Imagerie',
  ];

  static const _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'î': 'i', 'ï': 'i', 'í': 'i', //
    'ô': 'o', 'ö': 'o', 'ó': 'o', //
    'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u', //
    'ç': 'c', 'ÿ': 'y',
  };

  /// Lower-case, accent-free, trimmed text ("Pédiatrie" -> "pediatrie").
  static String normalize(String text) {
    final lower = text.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString();
  }

  /// Name or specialty contains [query], and the category matches [chip].
  static List<Clinic> filter(
    List<Clinic> clinics, {
    String query = '',
    String chip = allCategories,
    ClinicFilter filter = const ClinicFilter(),
  }) {
    final q = normalize(query);
    final result = clinics.where((c) {
      final matchesText =
          q.isEmpty ||
          normalize(c.name).contains(q) ||
          normalize(c.specialty).contains(q);
      final matchesChip = chip == allCategories || c.category == chip;
      final matchesOpen = !filter.openNow || !c.isPaused;
      return matchesText && matchesChip && matchesOpen;
    }).toList();
    switch (filter.sort) {
      case ClinicSort.nearest:
        result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case ClinicSort.leastWait:
        result.sort((a, b) => a.waiting.compareTo(b.waiting));
      case ClinicSort.topRated:
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return result;
  }
}
