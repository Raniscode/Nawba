import 'package:equatable/equatable.dart';

class ActiveTicket extends Equatable {
  final String id;
  final String clinicId;
  final String clinicName;
  final String specialty;
  final String number;
  final int nowServing;
  final int position;
  final int totalInQueue;
  final int remainingPatients;
  final int etaMinutes;
  final int travelMinutes;
  final int arrivalMinutes;
  final String updatedAgo;
  final bool urgentMode;
  final bool arrivalConfirmed;

  const ActiveTicket({
    required this.id,
    required this.clinicId,
    required this.clinicName,
    required this.specialty,
    required this.number,
    required this.nowServing,
    required this.position,
    required this.totalInQueue,
    required this.remainingPatients,
    required this.etaMinutes,
    required this.travelMinutes,
    required this.arrivalMinutes,
    required this.updatedAgo,
    this.urgentMode = false,
    this.arrivalConfirmed = false,
  });

  /// SQLite `active_tickets` row mapping.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clinic_id': clinicId,
      'clinic_name': clinicName,
      'specialty': specialty,
      'number': number,
      'now_serving': nowServing,
      'position': position,
      'total_in_queue': totalInQueue,
      'remaining_patients': remainingPatients,
      'eta_minutes': etaMinutes,
      'travel_minutes': travelMinutes,
      'arrival_minutes': arrivalMinutes,
      'updated_ago': updatedAgo,
      'urgent_mode': urgentMode ? 1 : 0,
      'arrival_confirmed': arrivalConfirmed ? 1 : 0,
    };
  }

  factory ActiveTicket.fromMap(Map<String, dynamic> map) {
    return ActiveTicket(
      id: map['id'] as String,
      clinicId: map['clinic_id'] as String,
      clinicName: map['clinic_name'] as String,
      specialty: map['specialty'] as String,
      number: map['number'] as String,
      nowServing: (map['now_serving'] as num).toInt(),
      position: (map['position'] as num).toInt(),
      totalInQueue: (map['total_in_queue'] as num).toInt(),
      remainingPatients: (map['remaining_patients'] as num).toInt(),
      etaMinutes: (map['eta_minutes'] as num).toInt(),
      travelMinutes: (map['travel_minutes'] as num).toInt(),
      arrivalMinutes: (map['arrival_minutes'] as num).toInt(),
      updatedAgo: map['updated_ago'] as String,
      urgentMode: (map['urgent_mode'] as num?) == 1,
      arrivalConfirmed: (map['arrival_confirmed'] as num?) == 1,
    );
  }

  /// Supabase `public.tickets` payload mapping.
  String get supabaseStatus {
    if (arrivalConfirmed) return 'arrived';
    if (urgentMode) return 'urgent';
    return 'waiting';
  }

  Map<String, dynamic> toJson({
    String patientName = 'Patient Mobile',
    String? patientPhone,
    String? fcmToken,
  }) {
    return {
      'id': id,
      'clinic_id': clinicId,
      'clinic_name': clinicName,
      'specialty': specialty,
      'patient_name': patientName,
      'patient_phone': patientPhone,
      'ticket_number': number,
      'status': supabaseStatus,
      'is_priority': false,
      'is_walk_in': false,
      'position': position,
      'eta_minutes': etaMinutes,
      'fcm_token': fcmToken,
    };
  }

  factory ActiveTicket.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] as String?) ?? 'waiting';
    final pos = (json['position'] as num?)?.toInt() ?? 1;
    final eta = (json['eta_minutes'] as num?)?.toInt() ?? 30;
    return ActiveTicket(
      id: json['id'] as String,
      clinicId: (json['clinic_id'] as String?) ?? 'clinic_benali',
      clinicName: (json['clinic_name'] as String?) ?? 'Cabinet Dr Benali',
      specialty: (json['specialty'] as String?) ?? '',
      number: (json['ticket_number'] as String?) ?? 'A-27',
      nowServing: (json['now_serving'] as num?)?.toInt() ?? 14,
      position: pos,
      totalInQueue: (json['total_in_queue'] as num?)?.toInt() ?? pos,
      remainingPatients:
          (json['remaining_patients'] as num?)?.toInt() ??
          (pos - 1).clamp(0, 999),
      etaMinutes: eta,
      travelMinutes: (json['travel_minutes'] as num?)?.toInt() ?? 20,
      arrivalMinutes: (json['arrival_minutes'] as num?)?.toInt() ?? 700,
      updatedAgo: (json['updated_ago'] as String?) ?? "à l'instant",
      urgentMode: status == 'urgent',
      arrivalConfirmed: status == 'arrived',
    );
  }

  ActiveTicket copyWith({
    String? id,
    String? clinicId,
    String? clinicName,
    String? specialty,
    String? number,
    int? nowServing,
    int? position,
    int? totalInQueue,
    int? remainingPatients,
    int? etaMinutes,
    int? travelMinutes,
    int? arrivalMinutes,
    String? updatedAgo,
    bool? urgentMode,
    bool? arrivalConfirmed,
  }) {
    return ActiveTicket(
      id: id ?? this.id,
      clinicId: clinicId ?? this.clinicId,
      clinicName: clinicName ?? this.clinicName,
      specialty: specialty ?? this.specialty,
      number: number ?? this.number,
      nowServing: nowServing ?? this.nowServing,
      position: position ?? this.position,
      totalInQueue: totalInQueue ?? this.totalInQueue,
      remainingPatients: remainingPatients ?? this.remainingPatients,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      travelMinutes: travelMinutes ?? this.travelMinutes,
      arrivalMinutes: arrivalMinutes ?? this.arrivalMinutes,
      updatedAgo: updatedAgo ?? this.updatedAgo,
      urgentMode: urgentMode ?? this.urgentMode,
      arrivalConfirmed: arrivalConfirmed ?? this.arrivalConfirmed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    clinicId,
    clinicName,
    specialty,
    number,
    nowServing,
    position,
    totalInQueue,
    remainingPatients,
    etaMinutes,
    travelMinutes,
    arrivalMinutes,
    updatedAgo,
    urgentMode,
    arrivalConfirmed,
  ];
}
