enum TicketStatus {
  confirmed,
  alerted,
  waiting,
  inRoom,
  absent,
  alertExpired,
  noSmartphone,
  urgent,
}

class StaffTicket {
  final String number;
  final String name;
  final String? ageLabel;
  final String reason;
  TicketStatus status;
  final String arrival;
  bool isPriority;
  int estMinutes;
  final String source;

  StaffTicket({
    required this.number,
    required this.name,
    this.ageLabel,
    required this.reason,
    required this.status,
    required this.arrival,
    this.isPriority = false,
    required this.estMinutes,
    required this.source,
  });

  StaffTicket copyWith({
    String? number,
    String? name,
    String? ageLabel,
    String? reason,
    TicketStatus? status,
    String? arrival,
    bool? isPriority,
    int? estMinutes,
    String? source,
  }) {
    return StaffTicket(
      number: number ?? this.number,
      name: name ?? this.name,
      ageLabel: ageLabel ?? this.ageLabel,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      arrival: arrival ?? this.arrival,
      isPriority: isPriority ?? this.isPriority,
      estMinutes: estMinutes ?? this.estMinutes,
      source: source ?? this.source,
    );
  }
}

class StaffStatsDataset {
  final String periodLabel;
  final int patientsCount;
  final String patientsDelta;
  final int avgWaitMinutes;
  final String avgWaitDelta;
  final String? avgWaitNote;
  final String consultDuration;
  final String consultDurationNote;
  final String absenceRate;
  final String absenceDelta;
  final List<int> hourlyBars;
  final int adoptionRate;

  const StaffStatsDataset({
    required this.periodLabel,
    required this.patientsCount,
    required this.patientsDelta,
    required this.avgWaitMinutes,
    required this.avgWaitDelta,
    this.avgWaitNote,
    required this.consultDuration,
    required this.consultDurationNote,
    required this.absenceRate,
    required this.absenceDelta,
    required this.hourlyBars,
    required this.adoptionRate,
  });

  int get peakPatients {
    if (hourlyBars.isEmpty) return 0;
    return hourlyBars.reduce((a, b) => a > b ? a : b);
  }
}