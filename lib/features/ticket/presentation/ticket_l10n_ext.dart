import 'package:flutter/material.dart';
import 'package:nawba/l10n/app_localizations.dart';

/// Bilingual FR / AR helper for P2 screens (Ticket, Arrival, History, Profile).
/// Uses P1's generated AppLocalizations where guaranteed and falls back cleanly
/// based on the active Locale so RTL switches work instantaneously.
extension P2L10n on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  AppLocalizations? get _l10n => AppLocalizations.of(this);

  String _tr(String fr, String ar) => isArabic ? ar : fr;

  // --- Ticket Screen ---
  String get myTicketTitle =>
      _l10n?.myTicketTitle ?? _tr('Mon Ticket', 'تذكرتي');
  String get noActiveTicket => _tr('Aucun ticket actif', 'لا توجد تذكرة نشطة');
  String get noActiveTicketSub => _tr(
    'Choisissez un cabinet pour prendre votre ticket',
    'اختر عيادة للحصول على تذكرتك',
  );
  String get browseClinicsBtn => _tr('Voir les cabinets', 'تصفح العيادات');
  String get normalStateLabel => _tr('État Normal', 'الحالة العادية');
  String get urgentAlertLabel => _tr('Alerte Urgente', 'تنبيه عاجل');
  String get refreshBtn => _tr('Actualiser', 'تحديث');
  String get updateBtn => _tr('Mettre à jour', 'تحديث الحالة');
  String get cancelTicketBtn => _tr('Annuler le ticket', 'إلغاء التذكرة');
  String get cancelDialogTitle =>
      _tr('Annuler votre ticket ?', 'إلغاء تذكرتك؟');
  String get cancelDialogMessage => _tr(
    'Votre place dans la file d’attente sera libérée immédiatement.',
    'سيتم تحرير مكانك في طابور الانتظار فوراً.',
  );
  String get confirmBtn =>
      _l10n?.confirmBtn ?? _tr('Oui, annuler', 'نعم، إلغاء');
  String get cancelBtn => _l10n?.cancelBtn ?? _tr('Non', 'لا');
  String syncedUpdatedAgo(String ago) =>
      _tr('Synchronisé • Mis à jour $ago', 'متزامن • تم التحديث $ago');
  String get yourTicketUpper => _tr('VOTRE TICKET', 'تذكرتك');
  String nowServingLabel(int n) =>
      _tr('Actuellement en salle de soins : A-$n', 'قيد الفحص حالياً: A-$n');
  String queuePositionLabel(int pos, int total) =>
      _tr('Nawba : $pos sur $total', 'دورك: $pos من $total');
  String remainingPatientsLabel(int n) =>
      _tr('Reste $n patients', 'بقي $n مرضى');
  String remainingChipLabel(int n) =>
      _tr('$n patients restants', '$n مرضى متبقين');
  String estimatedWaitLabel(int min) => _tr(
    "Temps d'attente estimé : environ $min min",
    'وقت الانتظار المتوقع: حوالي $min دقيقة',
  );
  String get estimateTravelTitle =>
      _tr('Estimez le temps de trajet', 'قدّر وقت التنقل');
  String recommendedLeaveAt(String hhmm) =>
      _tr('Départ conseillé $hhmm', 'وقت المغادرة المقترح $hhmm');
  String get healthBookTitle =>
      _tr('Pensez à apporter le carnet de santé', 'تذكر إحضار الدفتر الصحي');
  String get healthBookBody => _tr(
    'Présentez votre carnet de santé et vos derniers bilans au secrétariat lors de votre appel.',
    'قدّم دفترك الصحي وآخر التحاليل للاستقبال عند استدعائك.',
  );
  String get urgentBannerTitle =>
      _l10n?.urgentTitle ??
      _tr('URGENCE • Votre tour approche', 'عاجل • اقترب دورك');
  String urgentBannerHeadline(int n) => _tr(
    'Plus que $n patients avant vous. Confirmez que vous venez !',
    'بقي $n مرضى فقط قبلك. أكد حضورك الآن!',
  );
  String get urgentBannerSub => _tr(
    'Merci de confirmer votre arrivée pour garder votre place.',
    'يرجى تأكيد وصولك للحفاظ على مكانك في الطابور.',
  );
  String get timeRemainingLabel => _tr('Temps restant', 'الوقت المتبقي');
  String get imComingBtn =>
      _l10n?.imComingBtn ??
      _tr('Je viens (Confirmer mon arrivée)', 'أنا قادم (تأكيد حضوري)');
  String get urgentWarningFooter => _tr(
    'Sans confirmation, votre ticket sera reculé de 5 places',
    'بدون تأكيد، سيتم تأخير تذكرتك بـ 5 أماكن',
  );
  String get unexpectedDelayPrompt =>
      _tr('Un imprévu sur la route ?', 'هل واجهت طارئاً في الطريق؟');
  String get cedePlaceBtn =>
      _tr('Céder ma place (+10 min)', 'التنازل عن مكاني (+10 د)');
  String get cedeDialogTitle => _tr('Céder votre place ?', 'التنازل عن مكانك؟');
  String get cedeDialogMessage => _tr(
    'Votre passage sera décalé de 10 minutes pour laisser passer le patient suivant.',
    'سيتم تأخير موعدك بـ 10 دقائق للسماح للمريض التالي بالمرور.',
  );
  String get cedeConfirmBtn => _tr('Oui, céder', 'نعم، تنازل');
  String get fcmEmulatorReady =>
      _tr('FCM prêt (émulateur)', 'FCM جاهز (المحاكي)');
  String get algiersCenter => _tr('Alger Centre', 'الجزائر الوسطى');

  // --- Arrival Confirmed Screen ---
  String get arrivalConfirmedTitle =>
      _l10n?.arrivalConfirmedTitle ??
      _tr('Présence confirmée', 'تم تأكيد الحضور');
  String get receptionBadge => _tr("BORNE D'ACCUEIL", 'مكتب الاستقبال');
  String get arrivalSubtitle => _tr(
    "Le cabinet vous attend. Présentez-vous à l'accueil avec votre numéro de ticket.",
    'العيادة في انتظارك. توجه إلى الاستقبال برقم تذكرتك.',
  );
  String get callNumberUpper => _tr("NUMÉRO D'APPEL", 'رقم النداء');
  String get defaultClinicLabel => _tr('Cabinet médical', 'عيادة طبية');
  String get activeQueueLabel => _tr('File active', 'الطابور النشط');
  String positionOfTotal(int pos, int total) =>
      _tr('Position $pos sur $total', 'المرتبة $pos من $total');
  String get arrivalValidatedChip => _tr('Arrivée validée', 'تم تأكيد الوصول');
  String get estimatedWaitShort =>
      _tr("Temps d'attente estimé", 'وقت الانتظار المتوقع');
  String approxMinutes(int min) => _tr('~ $min minutes', '~ $min دقيقة');
  String get liveTrackingTitle =>
      _tr('Suivi en direct activé', 'المتابعة المباشرة مفعّلة');
  String get liveTrackingBody => _tr(
    'Gardez votre téléphone à portée : vous serez notifié quand ce sera votre tour.',
    'أبقِ هاتفك قريباً: سيتم إشعارك فور حلول دورك.',
  );
  String get backToTicketBtn => _tr('Retour à mon ticket', 'العودة إلى تذكرتي');

  // --- History Screen ---
  String get historyTitle => _l10n?.navHistory ?? _tr('Historique', 'السجل');
  String get historyHeader => _tr('Historique de vos visites', 'سجل زياراتك');
  String get historySubheader => _tr(
    'Suivi chronologique de vos passages en cabinet',
    'متابعة زمنية لمرورك بالعيادات الطبية',
  );
  String visitsThisMonthChip(int count) =>
      _tr('$count ce mois', '$count هذا الشهر');
  String get filterAll => _tr('Tous', 'الكل');
  String get filterThisMonth => _tr('Ce mois', 'هذا الشهر');
  String get filterThisYear => _tr('Cette année', 'هذه السنة');
  String get privacyTitle => _tr(
    'Protection et confidentialité médicale',
    'حماية وسرية البيانات الطبية',
  );
  String get privacyBody => _tr(
    'Nawba ne stocke aucune information médicale. Seuls vos tickets et horaires sont conservés.',
    'لا يخزن تطبيق نوبة أي معلومات طبية. يتم حفظ التذاكر والمواعيد فقط.',
  );
  String get privacyShort => _tr(
    'Nawba ne conserve aucune information médicale.',
    'لا يحتفظ نوبة بأي معلومات طبية.',
  );
  String get visitDetailBtn =>
      _tr('Voir le détail de la visite', 'عرض تفاصيل الزيارة');
  String get visitDetailSheetTitle =>
      _tr('Détail de la visite', 'تفاصيل الزيارة');
  String get ticketLabel => _tr('Ticket', 'التذكرة');
  String get dateLabel => _tr('Date', 'التاريخ');
  String get trackingLabel => _tr('Suivi', 'المتابعة');
  String get statusDone => _tr('Terminé', 'مكتملة');
  String get statusCancelled => _tr('Annulé par vous', 'ملغاة من طرفك');
  String get statusReleased => _tr('Ticket libéré', 'تذكرة محررة');
  String realWaitDetail(int min) =>
      _tr('Attente réelle : $min min', 'الانتظار الفعلي: $min دقيقة');
  String get noHistoryVisits =>
      _tr('Aucune visite enregistrée', 'لا توجد زيارات مسجلة');

  // --- Profile Screen ---
  String get profileTitle =>
      _l10n?.profileTitle ?? _tr('Profil', 'الملف الشخصي');
  String get patientRoleBadge => _tr('Patient', 'مريض');
  String get activeTicketsCard => _tr('Tickets actifs', 'التذاكر النشطة');
  String get oneWaitingLabel => _tr('1 en attente', '1 في الانتظار');
  String get noneLabel => _tr('Aucun', 'لا يوجد');
  String get accountStatusCard => _tr('Statut compte', 'حالة الحساب');
  String get upToDateLabel => _tr('À jour', 'محدّث');
  String get settingsUpper => _tr('PARAMÈTRES', 'الإعدادات');
  String get securedBadge => _tr('Sécurisé', 'آمن');
  String get languageLabel => _l10n?.languageLabel ?? _tr('Langue', 'اللغة');
  String get languageSubtitle =>
      _tr('Français (LTR) ou العربية (RTL)', 'الفرنسية أو العربية');
  String get frenchLang => _l10n?.frenchLang ?? 'Français';
  String get arabicLang => _l10n?.arabicLang ?? 'العربية';
  String get phoneLabel => _tr('Téléphone', 'رقم الهاتف');
  String get editPhoneTitle => _tr('Modifier le téléphone', 'تعديل رقم الهاتف');
  String get phoneFieldLabel => _tr('Numéro de téléphone', 'رقم الهاتف');
  String get saveBtn => _tr('Enregistrer', 'حفظ');
  String get notificationsTitle =>
      _tr('Notifications SMS et push', 'إشعارات الرسائل والتطبيق');
  String get notificationsSub =>
      _tr('Alertes en direct sur votre file', 'تنبيهات مباشرة حول دورك');
  String get ticketForRelativeTitle =>
      _tr('Ticket pour un proche', 'تذكرة لأحد الأقارب');
  String get ticketForRelativeSub => _tr(
    'Réserver au nom d’un membre de la famille',
    'الحجز باسم أحد أفراد العائلة',
  );
  String get relativeNameHint => _tr('Nom du proche', 'اسم القريب');
  String get logoutBtn =>
      _l10n?.logoutBtn ?? _tr('Se déconnecter', 'تسجيل الخروج');
  String get logoutDialogTitle => _tr('Se déconnecter ?', 'تسجيل الخروج؟');
  String get logoutDialogMessage => _tr(
    'Vous devrez ressaisir votre numéro de téléphone pour vous reconnecter.',
    'ستحتاج إلى إعادة إدخال رقم هاتفك لتسجيل الدخول مجدداً.',
  );
}
