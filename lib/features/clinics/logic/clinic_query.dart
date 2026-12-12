import '../data/models/clinic.dart';

/// Sort orders of the filter sheet (`ClinicSort.x.name` is the cubit's sortBy).
enum ClinicSort {
  nearest,
  leastWait,
  topRated;

  static ClinicSort parse(String value) => ClinicSort.values.firstWhere(
    (s) => s.name == value,
    orElse: () => ClinicSort.nearest,
  );
}

/// Pure search / filter / sort helpers (no Flutter, easy to unit test).
class ClinicQuery {
  ClinicQuery._();

  /// Category values stored on clinics ("Tous" = no category filter).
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
    final buffer = StringBuffer();
    for (final rune in text.toLowerCase().trim().runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString();
  }

  /// Name or specialty contains [query] (accent-insensitive), the category
  /// matches, paused clinics are hidden when [onlyOpen], then sorted.
  static List<Clinic> apply(
    List<Clinic> clinics, {
    String query = '',
    String category = allCategories,
    bool onlyOpen = false,
    ClinicSort sort = ClinicSort.nearest,
  }) {
    final q = normalize(query);
    final result = clinics.where((c) {
      final matchesText =
          q.isEmpty ||
          normalize(c.name).contains(q) ||
          normalize(c.specialty).contains(q);
      final matchesCategory =
          category == allCategories || c.category == category;
      final matchesOpen = !onlyOpen || !c.isPaused;
      return matchesText && matchesCategory && matchesOpen;
    }).toList();
    switch (sort) {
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
