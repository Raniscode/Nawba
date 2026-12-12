import 'visit_record.dart';

class VisitMock {
  static const List<VisitRecord> all = [
    VisitRecord(
      id: 'vis_seed_1',
      clinicName: 'Cabinet Dr Benali',
      specialty: 'Pédiatrie • Alger Centre',
      ticketNumber: 'A-09',
      visitDate: 'Dim. 29 Nov à 10:45',
      waitDurationMin: 38,
      status: VisitStatus.done,
    ),
    VisitRecord(
      id: 'vis_seed_2',
      clinicName: 'Laboratoire El Amel',
      specialty: 'Consultation • Alger',
      ticketNumber: 'B-04',
      visitDate: 'Jeu. 26 Nov à 09:10',
      waitDurationMin: 0,
      status: VisitStatus.cancelled,
    ),
    VisitRecord(
      id: 'vis_seed_3',
      clinicName: "Centre d'imagerie Saïd",
      specialty: 'Consultation • Hydra',
      ticketNumber: 'C-18',
      visitDate: 'Mar. 24 Nov à 14:20',
      waitDurationMin: 5,
      status: VisitStatus.released,
    ),
    VisitRecord(
      id: 'vis_seed_4',
      clinicName: 'Cabinet Dr Meziane',
      specialty: 'Cardiologie • Kouba',
      ticketNumber: 'A-11',
      visitDate: 'Mar. 20 Oct à 11:05',
      waitDurationMin: 52,
      status: VisitStatus.done,
    ),
  ];
}
