import 'package:equatable/equatable.dart';

import '../../../ticket/data/models/active_ticket.dart';

enum VisitStatus { done, cancelled, released }

class VisitRecord extends Equatable {
  final String id;
  final String clinicName;
  final String specialty;
  final String visitDate;
  final String ticketNumber;
  final int waitDurationMin;
  final VisitStatus status;

  const VisitRecord({
    required this.id,
    required this.clinicName,
    required this.specialty,
    required this.visitDate,
    required this.ticketNumber,
    required this.waitDurationMin,
    required this.status,
  });

  bool get inThisMonth {
    final lower = visitDate.toLowerCase();
    return lower.contains('déc') ||
        lower.contains('dec') ||
        lower.contains('nov') ||
        lower.contains("aujourd'hui") ||
        lower.contains('2026-12');
  }

  static String _statusToDb(VisitStatus status) {
    switch (status) {
      case VisitStatus.done:
        return 'done';
      case VisitStatus.cancelled:
        return 'cancelled';
      case VisitStatus.released:
        return 'released';
    }
  }

  static VisitStatus _statusFromDb(String raw) {
    switch (raw.toLowerCase()) {
      case 'cancelled':
        return VisitStatus.cancelled;
      case 'released':
        return VisitStatus.released;
      case 'done':
      case 'completed':
      case 'arrived':
      default:
        return VisitStatus.done;
    }
  }

  /// SQLite `visit_history` row mapping.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clinic_name': clinicName,
      'specialty': specialty,
      'visit_date': visitDate,
      'ticket_number': ticketNumber,
      'wait_duration_min': waitDurationMin,
      'status': _statusToDb(status),
    };
  }

  factory VisitRecord.fromMap(Map<String, dynamic> map) {
    return VisitRecord(
      id: map['id'] as String,
      clinicName: map['clinic_name'] as String,
      specialty: map['specialty'] as String,
      visitDate: map['visit_date'] as String,
      ticketNumber: map['ticket_number'] as String,
      waitDurationMin: (map['wait_duration_min'] as num).toInt(),
      status: _statusFromDb(map['status'] as String),
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory VisitRecord.fromJson(Map<String, dynamic> json) =>
      VisitRecord.fromMap(json);

  factory VisitRecord.fromConfirmedTicket(ActiveTicket ticket) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return VisitRecord(
      id: 'vis_${now.millisecondsSinceEpoch}',
      clinicName: ticket.clinicName,
      specialty: ticket.specialty,
      visitDate: "Aujourd'hui à $hh:$mm",
      ticketNumber: ticket.number,
      waitDurationMin: ticket.etaMinutes,
      status: VisitStatus.done,
    );
  }

  @override
  List<Object?> get props => [
    id,
    clinicName,
    specialty,
    visitDate,
    ticketNumber,
    waitDurationMin,
    status,
  ];
}
