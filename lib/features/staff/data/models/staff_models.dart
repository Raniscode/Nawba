import 'package:equatable/equatable.dart';

class QueuePatient extends Equatable {
  final String id;
  final String clinicId;
  final String clinicName;
  final String specialty;
  final String patientName;
  final String? patientPhone;
  final String ticketNumber;
  final String status; // waiting | urgent | arrived | completed | absent
  final bool isPriority;
  final bool isWalkIn;
  final int position;
  final int etaMinutes;
  final String? fcmToken;
  final DateTime createdAt;

  const QueuePatient({
    required this.id,
    required this.clinicId,
    required this.clinicName,
    required this.specialty,
    required this.patientName,
    this.patientPhone,
    required this.ticketNumber,
    this.status = 'waiting',
    this.isPriority = false,
    this.isWalkIn = false,
    this.position = 1,
    this.etaMinutes = 15,
    this.fcmToken,
    required this.createdAt,
  });

  QueuePatient copyWith({
    String? id,
    String? clinicId,
    String? clinicName,
    String? specialty,
    String? patientName,
    String? patientPhone,
    String? ticketNumber,
    String? status,
    bool? isPriority,
    bool? isWalkIn,
    int? position,
    int? etaMinutes,
    String? fcmToken,
    DateTime? createdAt,
  }) {
    return QueuePatient(
      id: id ?? this.id,
      clinicId: clinicId ?? this.clinicId,
      clinicName: clinicName ?? this.clinicName,
      specialty: specialty ?? this.specialty,
      patientName: patientName ?? this.patientName,
      patientPhone: patientPhone ?? this.patientPhone,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      status: status ?? this.status,
      isPriority: isPriority ?? this.isPriority,
      isWalkIn: isWalkIn ?? this.isWalkIn,
      position: position ?? this.position,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clinic_id': clinicId,
      'clinic_name': clinicName,
      'specialty': specialty,
      'patient_name': patientName,
      'patient_phone': patientPhone,
      'ticket_number': ticketNumber,
      'status': status,
      'is_priority': isPriority ? 1 : 0,
      'is_walk_in': isWalkIn ? 1 : 0,
      'position': position,
      'eta_minutes': etaMinutes,
      'fcm_token': fcmToken,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory QueuePatient.fromMap(Map<String, dynamic> map) {
    return QueuePatient(
      id: map['id']?.toString() ?? '',
      clinicId: map['clinic_id']?.toString() ?? 'clinic_benali',
      clinicName: map['clinic_name']?.toString() ?? 'Clinique Benali',
      specialty: map['specialty']?.toString() ?? 'Médecine Générale',
      patientName: map['patient_name']?.toString() ?? 'Patient Mobile',
      patientPhone: map['patient_phone']?.toString(),
      ticketNumber: map['ticket_number']?.toString() ?? 'A-01',
      status: map['status']?.toString() ?? 'waiting',
      isPriority: map['is_priority'] == true || map['is_priority'] == 1,
      isWalkIn: map['is_walk_in'] == true || map['is_walk_in'] == 1,
      position: (map['position'] as num?)?.toInt() ?? 1,
      etaMinutes: (map['eta_minutes'] as num?)?.toInt() ?? 15,
      fcmToken: map['fcm_token']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clinic_id': clinicId,
      'clinic_name': clinicName,
      'specialty': specialty,
      'patient_name': patientName,
      'patient_phone': patientPhone,
      'ticket_number': ticketNumber,
      'status': status,
      'is_priority': isPriority,
      'is_walk_in': isWalkIn,
      'position': position,
      'eta_minutes': etaMinutes,
      'fcm_token': fcmToken,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory QueuePatient.fromJson(Map<String, dynamic> json) =>
      QueuePatient.fromMap(json);

  @override
  List<Object?> get props => [
    id,
    clinicId,
    clinicName,
    specialty,
    patientName,
    patientPhone,
    ticketNumber,
    status,
    isPriority,
    isWalkIn,
    position,
    etaMinutes,
    fcmToken,
    createdAt,
  ];
}

class StaffMock {
  static List<QueuePatient> initialQueue(String clinicId) {
    final now = DateTime.now();
    return [
      QueuePatient(
        id: 'seed_tkt_14',
        clinicId: clinicId,
        clinicName: 'Clinique Benali',
        specialty: 'Médecine Générale',
        patientName: 'Amine Boudiaf',
        ticketNumber: 'A-14',
        status: 'arrived',
        isPriority: false,
        isWalkIn: false,
        position: 1,
        etaMinutes: 0,
        createdAt: now.subtract(const Duration(minutes: 42)),
      ),
      QueuePatient(
        id: 'seed_tkt_15',
        clinicId: clinicId,
        clinicName: 'Clinique Benali',
        specialty: 'Cardiologie',
        patientName: 'Fatima Zohra Khelifi',
        ticketNumber: 'P-03',
        status: 'waiting',
        isPriority: true,
        isWalkIn: false,
        position: 2,
        etaMinutes: 10,
        createdAt: now.subtract(const Duration(minutes: 35)),
      ),
      QueuePatient(
        id: 'seed_tkt_16',
        clinicId: clinicId,
        clinicName: 'Clinique Benali',
        specialty: 'Médecine Générale',
        patientName: 'Karim Mansouri',
        ticketNumber: 'A-15',
        status: 'waiting',
        isPriority: false,
        isWalkIn: true,
        position: 3,
        etaMinutes: 20,
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      QueuePatient(
        id: 'seed_tkt_17',
        clinicId: clinicId,
        clinicName: 'Clinique Benali',
        specialty: 'Pédiatrie',
        patientName: 'Meriem Benhamou',
        ticketNumber: 'A-16',
        status: 'waiting',
        isPriority: false,
        isWalkIn: false,
        position: 4,
        etaMinutes: 30,
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
    ];
  }
}
