import 'clinic.dart';

/// Demo clinics: seeded into sqflite when Supabase and the cache are empty,
/// and source of the display extras (doctor, hours, rating...).
class ClinicMock {
  ClinicMock._();

  static const List<Clinic> all = [
    Clinic(
      id: 'clinic_benali',
      name: 'Cabinet Dr Benali',
      specialty: 'Pédiatrie et Néonatalogie',
      address: '14 Bd Didouche Mourad, Alger',
      phone: '+213 21 63 45 12',
      latitude: 36.7700,
      longitude: 3.0560,
      status: 'Ouvert',
      waiting: 12,
      eta: '~45 min',
      updated: 'il y a 2 min',
      category: 'Pédiatrie',
      doctor: 'Dr Youcef Benali, pédiatre',
      hours: 'Sam – Jeu · 08h00 – 16h00',
      rating: 4.8,
    ),
    Clinic(
      id: 'clinic_el_amel',
      name: 'Laboratoire El Amel',
      specialty: 'Analyses médicales',
      address: '32 Rue Hassiba Ben Bouali',
      phone: '+213 21 65 22 40',
      latitude: 36.7605,
      longitude: 3.0595,
      status: 'Ouvert',
      waiting: 6,
      eta: '~20 min',
      updated: "à l'instant",
      category: 'Laboratoire',
      doctor: 'Dr Samia Ouali, biologiste',
      hours: 'Sam – Jeu · 07h30 – 15h00',
      rating: 4.6,
    ),
    Clinic(
      id: 'clinic_said',
      name: "Centre d'imagerie Saïd",
      specialty: 'IRM et Scanner',
      address: 'Hydra',
      phone: '+213 23 48 11 09',
      latitude: 36.7440,
      longitude: 3.0280,
      status: 'Ouvert',
      waiting: 9,
      eta: '~40 min',
      updated: 'il y a 5 min',
      category: 'Imagerie',
      doctor: 'Dr Karim Saïd, radiologue',
      hours: 'Sam – Jeu · 08h00 – 18h00',
      rating: 4.4,
    ),
    Clinic(
      id: 'clinic_meziane',
      name: 'Cabinet Dr Meziane',
      specialty: 'Cardiologie et Écho-Doppler',
      address: 'Kouba',
      phone: '+213 23 70 56 18',
      latitude: 36.7280,
      longitude: 3.0850,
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
    ),
  ];

  static final Clinic benali = all[0];

  static Clinic? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
