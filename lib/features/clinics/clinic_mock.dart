import 'clinic.dart';

/// Dummy clinics of the patient app (no backend).
class ClinicMock {
  ClinicMock._();

  static const List<Clinic> all = [
    Clinic(
      name: 'Cabinet Dr Benali',
      specialty: 'Pédiatrie et Néonatalogie',
      address: '14 Bd Didouche Mourad, Alger',
      status: 'Ouvert',
      waiting: 12,
      eta: '~45 min',
      updated: 'il y a 2 min',
      category: 'Pédiatrie',
      doctor: 'Dr Youcef Benali, pédiatre',
      hours: 'Sam – Jeu · 08h00 – 16h00',
      rating: 4.8,
      distanceKm: 1.2,
    ),
    Clinic(
      name: 'Laboratoire El Amel',
      specialty: 'Analyses médicales',
      address: '32 Rue Hassiba Ben Bouali',
      status: 'Ouvert',
      waiting: 6,
      eta: '~20 min',
      updated: "à l'instant",
      category: 'Laboratoire',
      doctor: 'Dr Samia Ouali, biologiste',
      hours: 'Sam – Jeu · 07h30 – 15h00',
      rating: 4.6,
      distanceKm: 2.1,
    ),
    Clinic(
      name: "Centre d'imagerie Saïd",
      specialty: 'IRM et Scanner',
      address: 'Hydra',
      status: 'Ouvert',
      waiting: 9,
      eta: '~40 min',
      updated: 'il y a 5 min',
      category: 'Imagerie',
      doctor: 'Dr Karim Saïd, radiologue',
      hours: 'Sam – Jeu · 08h00 – 18h00',
      rating: 4.4,
      distanceKm: 4.5,
    ),
    Clinic(
      name: 'Cabinet Dr Meziane',
      specialty: 'Cardiologie et Écho-Doppler',
      address: 'Kouba',
      status: 'Pause 11h30',
      waiting: 15,
      eta: '~1h15',
      updated: 'Reprise imminente',
      category: 'Cardiologie',
      isPaused: true,
      pauseNote: 'Pause du médecin depuis 11h30. Reprise imminente.',
      doctor: 'Dr Rachid Meziane, cardiologue',
      hours: 'Sam – Jeu · 09h00 – 17h00',
      rating: 4.7,
      distanceKm: 6.3,
    ),
  ];

  static final Clinic benali = all[0];
}
