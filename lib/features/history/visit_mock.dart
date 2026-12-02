import 'visit_record.dart';

class VisitMock {
  static const List<VisitRecord> all = [
    VisitRecord(
      clinic: 'Cabinet Dr Benali',
      specialty: 'Pédiatrie • Alger Centre',
      ticket: 'A-09',
      dateLabel: 'Dim. 29 Nov à 10:45',
      detail: 'Attente réelle : 38 min',
      status: VisitStatus.done,
      inThisMonth: true,
    ),
    VisitRecord(
      clinic: 'Laboratoire El Amel',
      specialty: 'Consultation • Alger',
      ticket: 'B-04',
      dateLabel: 'Jeu. 26 Nov à 09:10',
      detail: 'Motif : empêchement imprévu',
      status: VisitStatus.cancelled,
      inThisMonth: true,
    ),
    VisitRecord(
      clinic: "Centre d'imagerie Saïd",
      specialty: 'Consultation • Hydra',
      ticket: 'C-18',
      dateLabel: 'Mar. 24 Nov à 14:20',
      detail: 'Délai de confirmation de 5 min dépassé',
      status: VisitStatus.released,
      inThisMonth: true,
    ),
    VisitRecord(
      clinic: 'Cabinet Dr Meziane',
      specialty: 'Cardiologie • Kouba',
      ticket: 'A-11',
      dateLabel: 'Mar. 20 Oct à 11:05',
      detail: 'Attente réelle : 52 min',
      status: VisitStatus.done,
      inThisMonth: false,
    ),
  ];
}