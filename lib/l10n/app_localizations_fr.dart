// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Nawba';

  @override
  String get navClinics => 'Cliniques';

  @override
  String get navMyTicket => 'Mon ticket';

  @override
  String get navHistory => 'Historique';

  @override
  String get profileTooltip => 'Mon profil';

  @override
  String get backTooltip => 'Retour';

  @override
  String get closeTooltip => 'Fermer';

  @override
  String get networkBadge => 'Réseau Médical Algérie';

  @override
  String get heroHeadline => 'Ne perdez plus votre temps en salle d\'attente';

  @override
  String get heroSubtitle =>
      'Prenez votre ticket à distance et suivez la file en temps réel.';

  @override
  String get quickLoginTitle => 'Connexion rapide';

  @override
  String get secureLabel => 'Sécurisé';

  @override
  String get phoneLabel => 'Numéro de téléphone portable';

  @override
  String get phoneHint => '0550 12 34 56';

  @override
  String get getCodeBtn => 'Recevoir le code';

  @override
  String get smsNote =>
      'Un code à 6 chiffres vous sera envoyé par SMS. Aucun mot de passe à retenir.';

  @override
  String get familyTitle => 'Pour vous ou vos proches';

  @override
  String get familyBody =>
      'Prenez un ticket pour un enfant ou un parent avec le même numéro.';

  @override
  String get clinicsCountFooter =>
      'Plus de 140 cabinets & cliniques connectés aujourd\'hui';

  @override
  String get staffAccessBtn => 'Accès Secrétariat';

  @override
  String get otpTitle => 'Code de vérification';

  @override
  String otpSentTo(String phone) {
    return 'Nous avons envoyé un code à\n$phone';
  }

  @override
  String get changeNumberBtn => 'Modifier le numéro';

  @override
  String get resendCodeBtn => 'Renvoyer un nouveau code par SMS';

  @override
  String resendIn(String seconds) {
    return 'Renvoyer dans 0:$seconds';
  }

  @override
  String get codeResent => 'Nouveau code envoyé';

  @override
  String get confirmContinueBtn => 'Confirmer et continuer';

  @override
  String get smsProblem => 'Problème de réception SMS ? ';

  @override
  String get smsProblemAction => 'Demandez un appel vocal automatique';

  @override
  String get voiceCallSnack => 'Un appel vocal automatique va vous être passé.';

  @override
  String get eraseLabel => 'Effacer';

  @override
  String get clinicsTitle => 'Cliniques';

  @override
  String get locationLabel => 'Alger Centre';

  @override
  String activeClinics(int count) {
    return '$count cabinets actifs';
  }

  @override
  String get searchHint => 'Médecin, spécialité ou lab';

  @override
  String get filterTooltip => 'Filtrer';

  @override
  String get clearTooltip => 'Effacer';

  @override
  String get qrCardTitle => 'Sur place au guichet ?';

  @override
  String get qrCardBody => 'Scannez le QR pour entrer en file';

  @override
  String get scanQrBtn => 'Scanner';

  @override
  String get categoryAll => 'Tous';

  @override
  String get categoryPediatrics => 'Pédiatrie';

  @override
  String get categoryCardiology => 'Cardiologie';

  @override
  String get categoryLab => 'Laboratoire';

  @override
  String get categoryImaging => 'Imagerie';

  @override
  String get emptyClinicsTitle => 'Aucun cabinet trouvé';

  @override
  String get emptyClinicsBody =>
      'Essayez un autre mot-clé ou une autre spécialité.';

  @override
  String get resetSearchBtn => 'Réinitialiser la recherche';

  @override
  String get syncFooter => 'Flux synchronisé • Réseau 3G/4G optimisé';

  @override
  String waitingCount(int count) {
    return '$count en attente';
  }

  @override
  String etaLabel(String eta) {
    return '$eta estimé';
  }

  @override
  String updatedLabel(String ago) {
    return 'mis à jour $ago';
  }

  @override
  String get viewQueueBtn => 'Voir file d\'attente';

  @override
  String get openNow => 'Ouvert';

  @override
  String get paused => 'En pause';

  @override
  String get loadErrorRetry => 'Réessayer';

  @override
  String get loadErrorTitle => 'Impossible de charger les cabinets';

  @override
  String get offlineCacheBanner =>
      'Hors-ligne : cabinets affichés depuis le cache';

  @override
  String get loadingClinics => 'Chargement des cabinets…';

  @override
  String get filterTitle => 'Filtrer';

  @override
  String get openNowFilter => 'Ouvert maintenant';

  @override
  String get sortByLabel => 'Trier par';

  @override
  String get sortNearest => 'Plus proche';

  @override
  String get sortLeastWait => 'Moins d\'attente';

  @override
  String get sortTopRated => 'Mieux noté';

  @override
  String get applyBtn => 'Appliquer';

  @override
  String get resetBtn => 'Réinitialiser';

  @override
  String get counterOpen => 'Guichet Ouvert';

  @override
  String get queuePaused => 'File en pause';

  @override
  String get shareTooltip => 'Partager';

  @override
  String get bookmarkTooltip => 'Enregistrer';

  @override
  String get bookmarkSaved => 'Cabinet ajouté aux favoris';

  @override
  String get callTooltip => 'Appeler';

  @override
  String get openMapsHint => 'Ouvrir dans Maps';

  @override
  String get launchError => 'Impossible d\'ouvrir l\'application';

  @override
  String get liveQueueTitle => 'État de la file en direct';

  @override
  String get inConsultation => 'En consultation';

  @override
  String get waitingTile => 'En attente';

  @override
  String get estimatedWait => 'Attente estimée';

  @override
  String estimatedArrival(String time) {
    return 'arrivée estimée $time';
  }

  @override
  String get nextTicketIssued => 'Prochain numéro délivré';

  @override
  String ticketNumberLabel(int number) {
    return 'Ticket #$number';
  }

  @override
  String get averagePace => 'Rythme moyen';

  @override
  String pacePerPatient(String pace) {
    return '$pace / patient';
  }

  @override
  String get parentsNoticeTitle => 'Avis aux parents';

  @override
  String get parentsNoticeBody =>
      'Présentez-vous au guichet 10 minutes avant votre tour avec le carnet de santé.';

  @override
  String get oneTicketTitle => 'Un seul ticket actif par cabinet';

  @override
  String get oneTicketBody =>
      'Vous pourrez annuler ou céder votre place depuis « Mon ticket ».';

  @override
  String takeTicketBtn(int number) {
    return 'Prendre un ticket (N° #$number)';
  }

  @override
  String get freeNotice => 'Gratuit • Notification SMS et push en direct';

  @override
  String yourNumber(int number) {
    return 'Votre numéro : #$number';
  }

  @override
  String sheetQueueSummary(int count, String eta) {
    return '$count patients en attente • $eta';
  }

  @override
  String get confirmBtn => 'Confirmer';

  @override
  String get cancelBtn => 'Annuler';

  @override
  String get qrInstruction => 'Placez le QR code du cabinet dans le cadre';

  @override
  String get simulateScanBtn => 'Simuler le scan';

  @override
  String get cameraUnavailable =>
      'Caméra indisponible : utilisez « Simuler le scan »';

  @override
  String get unknownQr => 'QR code non reconnu';

  @override
  String get myTicketTitle => 'Mon Ticket';

  @override
  String get nowServing => 'En consultation';

  @override
  String get yourPosition => 'Votre position';

  @override
  String get remainingPatients => 'Patients restants';

  @override
  String get leaveAt => 'Départ conseillé';

  @override
  String get imComingBtn => 'Je viens (Confirmer mon arrivée)';

  @override
  String get urgentTitle => 'Votre tour approche !';

  @override
  String get arrivalConfirmedTitle => 'Présence confirmée';

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get languageLabel => 'Langue';

  @override
  String get frenchLang => 'Français';

  @override
  String get arabicLang => 'العربية';

  @override
  String get logoutBtn => 'Se déconnecter';

  @override
  String get staffPortalTitle => 'Espace Secrétariat';

  @override
  String get staffQueueTab => 'File';

  @override
  String get staffStatsTab => 'Statistiques';

  @override
  String get nextPatientBtn => 'Patient suivant';

  @override
  String get absentBtn => 'Absent';

  @override
  String get priorityBtn => 'Priorité';

  @override
  String get walkInBtn => 'Sans RDV';

  @override
  String get walkinBtn => 'Sans RDV';

  @override
  String get walkinBadge => 'Sans RDV';

  @override
  String get offlineModeLabel => 'Mode hors-ligne';

  @override
  String get pendingSyncLabel => 'Synchronisation en attente';

  @override
  String get syncNowBtn => 'Synchroniser';

  @override
  String get pauseQueueBtn => 'Pause';

  @override
  String get resumeQueueBtn => 'Reprendre';

  @override
  String get exitStaffMode => 'Quitter le mode secrétariat';

  @override
  String get waitingQueueTitle => 'File d\'attente';

  @override
  String get emptyQueueLabel => 'Aucun patient en attente';

  @override
  String get noActivePatientLabel => 'Aucun patient en consultation';

  @override
  String get patientNameLabel => 'Nom du patient';

  @override
  String get specialtyLabel => 'Spécialité';

  @override
  String get requiredFieldError => 'Champ obligatoire';

  @override
  String get urgentPrioritySubtitle => 'Passe en tête de file';

  @override
  String get dailyStatsTitle => 'Statistiques du jour';

  @override
  String get servedPatientsKpi => 'Patients traités';

  @override
  String get waitingPatientsKpi => 'Patients en attente';

  @override
  String get walkInPatientsKpi => 'Sans RDV';

  @override
  String get absentPatientsKpi => 'Absents';

  @override
  String get hourlyFlowChartTitle => 'Flux horaire';
}
