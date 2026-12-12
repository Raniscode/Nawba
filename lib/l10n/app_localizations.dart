import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nawba'**
  String get appTitle;

  /// No description provided for @navClinics.
  ///
  /// In fr, this message translates to:
  /// **'Cliniques'**
  String get navClinics;

  /// No description provided for @navMyTicket.
  ///
  /// In fr, this message translates to:
  /// **'Mon ticket'**
  String get navMyTicket;

  /// No description provided for @navHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;

  /// No description provided for @profileTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get profileTooltip;

  /// No description provided for @backTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get backTooltip;

  /// No description provided for @closeTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get closeTooltip;

  /// No description provided for @networkBadge.
  ///
  /// In fr, this message translates to:
  /// **'Réseau Médical Algérie'**
  String get networkBadge;

  /// No description provided for @heroHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Ne perdez plus votre temps en salle d\'attente'**
  String get heroHeadline;

  /// No description provided for @heroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Prenez votre ticket à distance et suivez la file en temps réel.'**
  String get heroSubtitle;

  /// No description provided for @quickLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion rapide'**
  String get quickLoginTitle;

  /// No description provided for @secureLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sécurisé'**
  String get secureLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone portable'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In fr, this message translates to:
  /// **'0550 12 34 56'**
  String get phoneHint;

  /// No description provided for @getCodeBtn.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code'**
  String get getCodeBtn;

  /// No description provided for @smsNote.
  ///
  /// In fr, this message translates to:
  /// **'Un code à 6 chiffres vous sera envoyé par SMS. Aucun mot de passe à retenir.'**
  String get smsNote;

  /// No description provided for @familyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous ou vos proches'**
  String get familyTitle;

  /// No description provided for @familyBody.
  ///
  /// In fr, this message translates to:
  /// **'Prenez un ticket pour un enfant ou un parent avec le même numéro.'**
  String get familyBody;

  /// No description provided for @clinicsCountFooter.
  ///
  /// In fr, this message translates to:
  /// **'Plus de 140 cabinets & cliniques connectés aujourd\'hui'**
  String get clinicsCountFooter;

  /// No description provided for @staffAccessBtn.
  ///
  /// In fr, this message translates to:
  /// **'Accès Secrétariat'**
  String get staffAccessBtn;

  /// No description provided for @otpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de vérification'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un code à\n{phone}'**
  String otpSentTo(String phone);

  /// No description provided for @changeNumberBtn.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le numéro'**
  String get changeNumberBtn;

  /// No description provided for @resendCodeBtn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer un nouveau code par SMS'**
  String get resendCodeBtn;

  /// No description provided for @resendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer dans 0:{seconds}'**
  String resendIn(String seconds);

  /// No description provided for @codeResent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code envoyé'**
  String get codeResent;

  /// No description provided for @confirmContinueBtn.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer et continuer'**
  String get confirmContinueBtn;

  /// No description provided for @smsProblem.
  ///
  /// In fr, this message translates to:
  /// **'Problème de réception SMS ? '**
  String get smsProblem;

  /// No description provided for @smsProblemAction.
  ///
  /// In fr, this message translates to:
  /// **'Demandez un appel vocal automatique'**
  String get smsProblemAction;

  /// No description provided for @voiceCallSnack.
  ///
  /// In fr, this message translates to:
  /// **'Un appel vocal automatique va vous être passé.'**
  String get voiceCallSnack;

  /// No description provided for @eraseLabel.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get eraseLabel;

  /// No description provided for @clinicsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Cliniques'**
  String get clinicsTitle;

  /// No description provided for @locationLabel.
  ///
  /// In fr, this message translates to:
  /// **'Alger Centre'**
  String get locationLabel;

  /// No description provided for @activeClinics.
  ///
  /// In fr, this message translates to:
  /// **'{count} cabinets actifs'**
  String activeClinics(int count);

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Médecin, spécialité ou lab'**
  String get searchHint;

  /// No description provided for @filterTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer'**
  String get filterTooltip;

  /// No description provided for @clearTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clearTooltip;

  /// No description provided for @qrCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sur place au guichet ?'**
  String get qrCardTitle;

  /// No description provided for @qrCardBody.
  ///
  /// In fr, this message translates to:
  /// **'Scannez le QR pour entrer en file'**
  String get qrCardBody;

  /// No description provided for @scanQrBtn.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get scanQrBtn;

  /// No description provided for @categoryAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get categoryAll;

  /// No description provided for @categoryPediatrics.
  ///
  /// In fr, this message translates to:
  /// **'Pédiatrie'**
  String get categoryPediatrics;

  /// No description provided for @categoryCardiology.
  ///
  /// In fr, this message translates to:
  /// **'Cardiologie'**
  String get categoryCardiology;

  /// No description provided for @categoryLab.
  ///
  /// In fr, this message translates to:
  /// **'Laboratoire'**
  String get categoryLab;

  /// No description provided for @categoryImaging.
  ///
  /// In fr, this message translates to:
  /// **'Imagerie'**
  String get categoryImaging;

  /// No description provided for @emptyClinicsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun cabinet trouvé'**
  String get emptyClinicsTitle;

  /// No description provided for @emptyClinicsBody.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot-clé ou une autre spécialité.'**
  String get emptyClinicsBody;

  /// No description provided for @resetSearchBtn.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la recherche'**
  String get resetSearchBtn;

  /// No description provided for @syncFooter.
  ///
  /// In fr, this message translates to:
  /// **'Flux synchronisé • Réseau 3G/4G optimisé'**
  String get syncFooter;

  /// No description provided for @waitingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} en attente'**
  String waitingCount(int count);

  /// No description provided for @etaLabel.
  ///
  /// In fr, this message translates to:
  /// **'{eta} estimé'**
  String etaLabel(String eta);

  /// No description provided for @updatedLabel.
  ///
  /// In fr, this message translates to:
  /// **'mis à jour {ago}'**
  String updatedLabel(String ago);

  /// No description provided for @viewQueueBtn.
  ///
  /// In fr, this message translates to:
  /// **'Voir file d\'attente'**
  String get viewQueueBtn;

  /// No description provided for @openNow.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get openNow;

  /// No description provided for @paused.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get paused;

  /// No description provided for @loadErrorRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get loadErrorRetry;

  /// No description provided for @loadErrorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les cabinets'**
  String get loadErrorTitle;

  /// No description provided for @offlineCacheBanner.
  ///
  /// In fr, this message translates to:
  /// **'Hors-ligne : cabinets affichés depuis le cache'**
  String get offlineCacheBanner;

  /// No description provided for @loadingClinics.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des cabinets…'**
  String get loadingClinics;

  /// No description provided for @filterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer'**
  String get filterTitle;

  /// No description provided for @openNowFilter.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert maintenant'**
  String get openNowFilter;

  /// No description provided for @sortByLabel.
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get sortByLabel;

  /// No description provided for @sortNearest.
  ///
  /// In fr, this message translates to:
  /// **'Plus proche'**
  String get sortNearest;

  /// No description provided for @sortLeastWait.
  ///
  /// In fr, this message translates to:
  /// **'Moins d\'attente'**
  String get sortLeastWait;

  /// No description provided for @sortTopRated.
  ///
  /// In fr, this message translates to:
  /// **'Mieux noté'**
  String get sortTopRated;

  /// No description provided for @applyBtn.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get applyBtn;

  /// No description provided for @resetBtn.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get resetBtn;

  /// No description provided for @counterOpen.
  ///
  /// In fr, this message translates to:
  /// **'Guichet Ouvert'**
  String get counterOpen;

  /// No description provided for @queuePaused.
  ///
  /// In fr, this message translates to:
  /// **'File en pause'**
  String get queuePaused;

  /// No description provided for @shareTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareTooltip;

  /// No description provided for @bookmarkTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get bookmarkTooltip;

  /// No description provided for @bookmarkSaved.
  ///
  /// In fr, this message translates to:
  /// **'Cabinet ajouté aux favoris'**
  String get bookmarkSaved;

  /// No description provided for @callTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get callTooltip;

  /// No description provided for @openMapsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir dans Maps'**
  String get openMapsHint;

  /// No description provided for @launchError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir l\'application'**
  String get launchError;

  /// No description provided for @liveQueueTitle.
  ///
  /// In fr, this message translates to:
  /// **'État de la file en direct'**
  String get liveQueueTitle;

  /// No description provided for @inConsultation.
  ///
  /// In fr, this message translates to:
  /// **'En consultation'**
  String get inConsultation;

  /// No description provided for @waitingTile.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get waitingTile;

  /// No description provided for @estimatedWait.
  ///
  /// In fr, this message translates to:
  /// **'Attente estimée'**
  String get estimatedWait;

  /// No description provided for @estimatedArrival.
  ///
  /// In fr, this message translates to:
  /// **'arrivée estimée {time}'**
  String estimatedArrival(String time);

  /// No description provided for @nextTicketIssued.
  ///
  /// In fr, this message translates to:
  /// **'Prochain numéro délivré'**
  String get nextTicketIssued;

  /// No description provided for @ticketNumberLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ticket #{number}'**
  String ticketNumberLabel(int number);

  /// No description provided for @averagePace.
  ///
  /// In fr, this message translates to:
  /// **'Rythme moyen'**
  String get averagePace;

  /// No description provided for @pacePerPatient.
  ///
  /// In fr, this message translates to:
  /// **'{pace} / patient'**
  String pacePerPatient(String pace);

  /// No description provided for @parentsNoticeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis aux parents'**
  String get parentsNoticeTitle;

  /// No description provided for @parentsNoticeBody.
  ///
  /// In fr, this message translates to:
  /// **'Présentez-vous au guichet 10 minutes avant votre tour avec le carnet de santé.'**
  String get parentsNoticeBody;

  /// No description provided for @oneTicketTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un seul ticket actif par cabinet'**
  String get oneTicketTitle;

  /// No description provided for @oneTicketBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez annuler ou céder votre place depuis « Mon ticket ».'**
  String get oneTicketBody;

  /// No description provided for @takeTicketBtn.
  ///
  /// In fr, this message translates to:
  /// **'Prendre un ticket (N° #{number})'**
  String takeTicketBtn(int number);

  /// No description provided for @freeNotice.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit • Notification SMS et push en direct'**
  String get freeNotice;

  /// No description provided for @yourNumber.
  ///
  /// In fr, this message translates to:
  /// **'Votre numéro : #{number}'**
  String yourNumber(int number);

  /// No description provided for @sheetQueueSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count} patients en attente • {eta}'**
  String sheetQueueSummary(int count, String eta);

  /// No description provided for @confirmBtn.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirmBtn;

  /// No description provided for @cancelBtn.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelBtn;

  /// No description provided for @qrInstruction.
  ///
  /// In fr, this message translates to:
  /// **'Placez le QR code du cabinet dans le cadre'**
  String get qrInstruction;

  /// No description provided for @simulateScanBtn.
  ///
  /// In fr, this message translates to:
  /// **'Simuler le scan'**
  String get simulateScanBtn;

  /// No description provided for @cameraUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Caméra indisponible : utilisez « Simuler le scan »'**
  String get cameraUnavailable;

  /// No description provided for @unknownQr.
  ///
  /// In fr, this message translates to:
  /// **'QR code non reconnu'**
  String get unknownQr;

  /// No description provided for @myTicketTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon Ticket'**
  String get myTicketTitle;

  /// No description provided for @nowServing.
  ///
  /// In fr, this message translates to:
  /// **'En consultation'**
  String get nowServing;

  /// No description provided for @yourPosition.
  ///
  /// In fr, this message translates to:
  /// **'Votre position'**
  String get yourPosition;

  /// No description provided for @remainingPatients.
  ///
  /// In fr, this message translates to:
  /// **'Patients restants'**
  String get remainingPatients;

  /// No description provided for @leaveAt.
  ///
  /// In fr, this message translates to:
  /// **'Départ conseillé'**
  String get leaveAt;

  /// No description provided for @imComingBtn.
  ///
  /// In fr, this message translates to:
  /// **'Je viens (Confirmer mon arrivée)'**
  String get imComingBtn;

  /// No description provided for @urgentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre tour approche !'**
  String get urgentTitle;

  /// No description provided for @arrivalConfirmedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Présence confirmée'**
  String get arrivalConfirmedTitle;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get profileTitle;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @frenchLang.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get frenchLang;

  /// No description provided for @arabicLang.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get arabicLang;

  /// No description provided for @logoutBtn.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logoutBtn;

  /// No description provided for @staffPortalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace Secrétariat'**
  String get staffPortalTitle;

  /// No description provided for @staffQueueTab.
  ///
  /// In fr, this message translates to:
  /// **'File'**
  String get staffQueueTab;

  /// No description provided for @staffStatsTab.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get staffStatsTab;

  /// No description provided for @nextPatientBtn.
  ///
  /// In fr, this message translates to:
  /// **'Patient suivant'**
  String get nextPatientBtn;

  /// No description provided for @absentBtn.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get absentBtn;

  /// No description provided for @priorityBtn.
  ///
  /// In fr, this message translates to:
  /// **'Priorité'**
  String get priorityBtn;

  /// No description provided for @walkInBtn.
  ///
  /// In fr, this message translates to:
  /// **'Sans RDV'**
  String get walkInBtn;

  /// No description provided for @walkinBtn.
  ///
  /// In fr, this message translates to:
  /// **'Sans RDV'**
  String get walkinBtn;

  /// No description provided for @walkinBadge.
  ///
  /// In fr, this message translates to:
  /// **'Sans RDV'**
  String get walkinBadge;

  /// No description provided for @offlineModeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors-ligne'**
  String get offlineModeLabel;

  /// No description provided for @pendingSyncLabel.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation en attente'**
  String get pendingSyncLabel;

  /// No description provided for @syncNowBtn.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser'**
  String get syncNowBtn;

  /// No description provided for @pauseQueueBtn.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pauseQueueBtn;

  /// No description provided for @resumeQueueBtn.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get resumeQueueBtn;

  /// No description provided for @exitStaffMode.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le mode secrétariat'**
  String get exitStaffMode;

  /// No description provided for @waitingQueueTitle.
  ///
  /// In fr, this message translates to:
  /// **'File d\'attente'**
  String get waitingQueueTitle;

  /// No description provided for @emptyQueueLabel.
  ///
  /// In fr, this message translates to:
  /// **'Aucun patient en attente'**
  String get emptyQueueLabel;

  /// No description provided for @noActivePatientLabel.
  ///
  /// In fr, this message translates to:
  /// **'Aucun patient en consultation'**
  String get noActivePatientLabel;

  /// No description provided for @patientNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du patient'**
  String get patientNameLabel;

  /// No description provided for @specialtyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Spécialité'**
  String get specialtyLabel;

  /// No description provided for @requiredFieldError.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get requiredFieldError;

  /// No description provided for @urgentPrioritySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Passe en tête de file'**
  String get urgentPrioritySubtitle;

  /// No description provided for @dailyStatsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques du jour'**
  String get dailyStatsTitle;

  /// No description provided for @servedPatientsKpi.
  ///
  /// In fr, this message translates to:
  /// **'Patients traités'**
  String get servedPatientsKpi;

  /// No description provided for @waitingPatientsKpi.
  ///
  /// In fr, this message translates to:
  /// **'Patients en attente'**
  String get waitingPatientsKpi;

  /// No description provided for @walkInPatientsKpi.
  ///
  /// In fr, this message translates to:
  /// **'Sans RDV'**
  String get walkInPatientsKpi;

  /// No description provided for @absentPatientsKpi.
  ///
  /// In fr, this message translates to:
  /// **'Absents'**
  String get absentPatientsKpi;

  /// No description provided for @hourlyFlowChartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Flux horaire'**
  String get hourlyFlowChartTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
