import 'clinic.dart';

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
  }) {
    final q = normalize(query);
    return clinics.where((c) {
      final matchesText =
          q.isEmpty ||
          normalize(c.name).contains(q) ||
          normalize(c.specialty).contains(q);
      final matchesChip = chip == allCategories || c.category == chip;
      return matchesText && matchesChip;
    }).toList();
  }
}
