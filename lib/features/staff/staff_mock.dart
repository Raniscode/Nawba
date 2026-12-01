import 'staff_models.dart';

class StaffMock {
  StaffMock._();

  static StaffTicket initialCurrent() {
    return StaffTicket(
      number: 'A-16',
      name: 'Karim B.',
      ageLabel: '3 ans',
      reason: 'Contrôle vaccinal • Carnet de santé',
      status: TicketStatus.inRoom,
      arrival: '10:15',
      isPriority: false,
      estMinutes: 0,
      source: 'Ticket App Nawba',
    );
  }

  static List<StaffTicket> initialQueue() {
    return [
      StaffTicket(
        number: 'A-25',
        name: 'Sofiane H.',
        ageLabel: '18 mois',
        reason: 'Fièvre 39.5° • Triage urgent',
        status: TicketStatus.urgent,
        arrival: '10:22',
        isPriority: true,
        estMinutes: 0,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-17',
        name: 'Sarah M.',
        reason: 'Nourrisson • Pesée mensuelle',
        status: TicketStatus.confirmed,
        arrival: '10:18',
        isPriority: false,
        estMinutes: 6,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-18',
        name: 'Yacine K.',
        reason: 'Consultation générale',
        status: TicketStatus.alerted,
        arrival: '10:25',
        isPriority: false,
        estMinutes: 18,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-19',
        name: 'Amina L.',
        reason: 'Vaccin rappel (11 mois)',
        status: TicketStatus.inRoom,
        arrival: '10:30',
        isPriority: false,
        estMinutes: 28,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-20',
        name: 'Mehdi T.',
        reason: 'Certificat de non-contre-indication',
        status: TicketStatus.waiting,
        arrival: '10:35',
        isPriority: false,
        estMinutes: 38,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-21',
        name: 'Selma B.',
        reason: 'Consultation générale',
        status: TicketStatus.alertExpired,
        arrival: '10:40',
        isPriority: false,
        estMinutes: 40,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-22',
        name: 'Omar Z.',
        reason: 'Consultation générale',
        status: TicketStatus.confirmed,
        arrival: '10:45',
        isPriority: false,
        estMinutes: 42,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-23',
        name: 'Walid C.',
        reason: 'Consultation générale',
        status: TicketStatus.noSmartphone,
        arrival: '10:48',
        isPriority: false,
        estMinutes: 43,
        source: 'Guichet physique',
      ),
      StaffTicket(
        number: 'A-24',
        name: 'Nesrine D.',
        reason: 'Suivi croissance',
        status: TicketStatus.waiting,
        arrival: '10:52',
        isPriority: false,
        estMinutes: 44,
        source: 'Ticket App Nawba',
      ),
      StaffTicket(
        number: 'A-26',
        name: 'Ines R.',
        reason: 'Consultation générale',
        status: TicketStatus.waiting,
        arrival: '10:55',
        isPriority: false,
        estMinutes: 45,
        source: 'Ticket App Nawba',
      ),
    ];
  }

  static const StaffStatsDataset statsSevenDays = StaffStatsDataset(
    periodLabel: '7 derniers jours',
    patientsCount: 48,
    patientsDelta: '+14% vs S-1',
    avgWaitMinutes: 26,
    avgWaitDelta: '-8 min',
    avgWaitNote: '<30m',
    consultDuration: '11,4 min',
    consultDurationNote: 'Cadence optimale',
    absenceRate: '3,8%',
    absenceDelta: '-14,2% (2/52)',
    hourlyBars: [3, 6, 9, 7, 4, 1, 6, 6, 4, 2],
    adoptionRate: 84,
  );

  static const StaffStatsDataset statsToday = StaffStatsDataset(
    periodLabel: "Aujourd'hui",
    patientsCount: 9,
    patientsDelta: '+2 vs hier',
    avgWaitMinutes: 24,
    avgWaitDelta: '-3 min',
    avgWaitNote: '<30m',
    consultDuration: '11,1 min',
    consultDurationNote: 'Cadence optimale',
    absenceRate: '0%',
    absenceDelta: '(0/9)',
    hourlyBars: [1, 2, 3, 3, 0, 0, 0, 0, 0, 0],
    adoptionRate: 81,
  );

  static const Map<String, StaffStatsDataset> statsDatasets = {
    '7 derniers jours': statsSevenDays,
    "Aujourd'hui": statsToday,
  };
}