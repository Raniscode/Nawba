import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A clinic / cabinet. Persisted in the `clinics` table (sqflite) and the
/// Supabase `clinics` table; display-only extras (doctor, hours...) default
/// to the demo values when a row does not carry them.
class Clinic extends Equatable {
  const Clinic({
    required this.id,
    required this.name,
    required this.specialty,
    required this.address,
    required this.status,
    required this.waiting,
    required this.eta,
    required this.updated,
    required this.category,
    this.phone = defaultPhone,
    this.latitude = defaultLatitude,
    this.longitude = defaultLongitude,
    this.isPaused = false,
    this.pauseNote,
    this.doctor = '',
    this.hours = '',
    this.nowServing = 14,
    this.nextTicket = 27,
    this.pace = '~7 min',
    this.estimatedArrival = '11h15',
    this.rating = 4.5,
  });

  static const defaultPhone = '+213 21 63 45 12';

  /// Alger Centre: reference point for "Plus proche" sorting.
  static const defaultLatitude = 36.7753;
  static const defaultLongitude = 3.0588;

  final String id;
  final String name;
  final String specialty;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;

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

  /// Distance in km from Alger Centre (haversine).
  double get distanceKm {
    const earthKm = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(latitude - defaultLatitude);
    final dLng = rad(longitude - defaultLongitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(defaultLatitude)) *
            math.cos(rad(latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// SQLite row (booleans stored as 0/1).
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'specialty': specialty,
    'address': address,
    'phone': phone,
    'latitude': latitude,
    'longitude': longitude,
    'status': status,
    'waiting': waiting,
    'eta': eta,
    'updated': updated,
    'category': category,
    'is_paused': isPaused ? 1 : 0,
    'pause_note': pauseNote,
  };

  factory Clinic.fromMap(Map<String, dynamic> map) => Clinic(
    id: map['id'] as String,
    name: map['name'] as String,
    specialty: map['specialty'] as String,
    address: map['address'] as String,
    phone: (map['phone'] as String?) ?? defaultPhone,
    latitude: (map['latitude'] as num?)?.toDouble() ?? defaultLatitude,
    longitude: (map['longitude'] as num?)?.toDouble() ?? defaultLongitude,
    status: map['status'] as String,
    waiting: (map['waiting'] as num).toInt(),
    eta: map['eta'] as String,
    updated: map['updated'] as String,
    category: map['category'] as String,
    isPaused: _asBool(map['is_paused']),
    pauseNote: map['pause_note'] as String?,
  );

  /// Supabase row (booleans as JSON booleans).
  Map<String, dynamic> toJson() => {...toMap(), 'is_paused': isPaused};

  factory Clinic.fromJson(Map<String, dynamic> json) => Clinic.fromMap(json);

  static bool _asBool(Object? v) => v == true || v == 1 || v == '1';

  /// Copies the display-only extras (doctor, hours...) from [other].
  Clinic withExtrasFrom(Clinic other) => Clinic(
    id: id,
    name: name,
    specialty: specialty,
    address: address,
    phone: phone,
    latitude: latitude,
    longitude: longitude,
    status: status,
    waiting: waiting,
    eta: eta,
    updated: updated,
    category: category,
    isPaused: isPaused,
    pauseNote: pauseNote,
    doctor: other.doctor,
    hours: other.hours,
    nowServing: other.nowServing,
    nextTicket: other.nextTicket,
    pace: other.pace,
    estimatedArrival: other.estimatedArrival,
    rating: other.rating,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    specialty,
    address,
    phone,
    latitude,
    longitude,
    status,
    waiting,
    eta,
    updated,
    category,
    isPaused,
    pauseNote,
  ];
}
