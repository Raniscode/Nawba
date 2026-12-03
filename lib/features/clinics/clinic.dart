/// A clinic / cabinet as shown in the patient app (dummy data only).
class Clinic {
  const Clinic({
    required this.name,
    required this.specialty,
    required this.address,
    required this.status,
    required this.waiting,
    required this.eta,
    required this.updated,
    required this.category,
    this.isPaused = false,
    this.pauseNote,
    this.doctor = '',
    this.hours = '',
    this.nowServing = 14,
    this.nextTicket = 27,
    this.pace = '~7 min',
    this.estimatedArrival = '11h15',
    this.rating = 4.5,
    this.distanceKm = 1.0,
  });

  final String name;
  final String specialty;
  final String address;

  /// "Ouvert" or e.g. "Pause 11h30".
  final String status;

  /// Patients currently waiting.
  final int waiting;

  /// Estimated wait, e.g. "~45 min".
  final String eta;

  /// Freshness label, e.g. "il y a 2 min".
  final String updated;

  /// Filter chip category: Pédiatrie, Cardiologie, Laboratoire, Imagerie.
  final String category;
  final bool isPaused;
  final String? pauseNote;

  final String doctor;
  final String hours;
  final int nowServing;
  final int nextTicket;
  final String pace;
  final String estimatedArrival;
  final double rating;
  final double distanceKm;
}
