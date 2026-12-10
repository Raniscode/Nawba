// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نوبة';

  @override
  String get navClinics => 'العيادات';

  @override
  String get navMyTicket => 'تذكرتي';

  @override
  String get navHistory => 'السجل';

  @override
  String get profileTooltip => 'ملفي الشخصي';

  @override
  String get backTooltip => 'رجوع';

  @override
  String get closeTooltip => 'إغلاق';

  @override
  String get networkBadge => 'الشبكة الطبية الجزائرية';

  @override
  String get heroHeadline => 'لا تضيّع وقتك في قاعة الانتظار بعد الآن';

  @override
  String get heroSubtitle => 'احجز تذكرتك عن بُعد وتابع الطابور مباشرة.';

  @override
  String get quickLoginTitle => 'دخول سريع';

  @override
  String get secureLabel => 'آمن';

  @override
  String get phoneLabel => 'رقم الهاتف المحمول';

  @override
  String get phoneHint => '0550 12 34 56';

  @override
  String get getCodeBtn => 'استلام الرمز';

  @override
  String get smsNote =>
      'سيصلك رمز من 6 أرقام عبر رسالة قصيرة. لا حاجة لكلمة مرور.';

  @override
  String get familyTitle => 'لك أو لأقاربك';

  @override
  String get familyBody => 'احجز تذكرة لطفل أو قريب بنفس الرقم.';

  @override
  String get clinicsCountFooter => 'أكثر من 140 عيادة ومركز متصل اليوم';

  @override
  String get staffAccessBtn => 'دخول الأمانة';

  @override
  String get otpTitle => 'رمز التحقق';

  @override
  String otpSentTo(String phone) {
    return 'أرسلنا رمزاً إلى\n$phone';
  }

  @override
  String get changeNumberBtn => 'تغيير الرقم';

  @override
  String get resendCodeBtn => 'إعادة إرسال رمز جديد';

  @override
  String resendIn(String seconds) {
    return 'إعادة الإرسال بعد 0:$seconds';
  }

  @override
  String get codeResent => 'تم إرسال رمز جديد';

  @override
  String get confirmContinueBtn => 'تأكيد ومتابعة';

  @override
  String get smsProblem => 'مشكلة في استلام الرسالة؟ ';

  @override
  String get smsProblemAction => 'اطلب مكالمة صوتية آلية';

  @override
  String get voiceCallSnack => 'ستتلقى مكالمة صوتية آلية.';

  @override
  String get eraseLabel => 'مسح';

  @override
  String get clinicsTitle => 'العيادات';

  @override
  String get locationLabel => 'الجزائر الوسطى';

  @override
  String activeClinics(int count) {
    return '$count عيادة نشطة';
  }

  @override
  String get searchHint => 'طبيب، تخصص أو مخبر';

  @override
  String get filterTooltip => 'تصفية';

  @override
  String get clearTooltip => 'مسح';

  @override
  String get qrCardTitle => 'في الشباك؟';

  @override
  String get qrCardBody => 'امسح رمز QR للدخول إلى الطابور';

  @override
  String get scanQrBtn => 'مسح';

  @override
  String get categoryAll => 'الكل';

  @override
  String get categoryPediatrics => 'طب الأطفال';

  @override
  String get categoryCardiology => 'أمراض القلب';

  @override
  String get categoryLab => 'مخبر';

  @override
  String get categoryImaging => 'الأشعة';

  @override
  String get emptyClinicsTitle => 'لم يتم العثور على عيادة';

  @override
  String get emptyClinicsBody => 'جرّب كلمة أو تخصصاً آخر.';

  @override
  String get resetSearchBtn => 'إعادة تعيين البحث';

  @override
  String get syncFooter => 'تدفق متزامن • محسّن لشبكات 3G/4G';

  @override
  String waitingCount(int count) {
    return '$count في الانتظار';
  }

  @override
  String etaLabel(String eta) {
    return '$eta متوقع';
  }

  @override
  String updatedLabel(String ago) {
    return 'حُدّث $ago';
  }

  @override
  String get viewQueueBtn => 'عرض الطابور';

  @override
  String get openNow => 'مفتوح';

  @override
  String get paused => 'متوقف مؤقتاً';

  @override
  String get loadErrorRetry => 'إعادة المحاولة';

  @override
  String get loadErrorTitle => 'تعذّر تحميل العيادات';

  @override
  String get offlineCacheBanner =>
      'غير متصل: العيادات معروضة من الذاكرة المحلية';

  @override
  String get loadingClinics => 'جارٍ تحميل العيادات…';

  @override
  String get filterTitle => 'تصفية';

  @override
  String get openNowFilter => 'مفتوح الآن';

  @override
  String get sortByLabel => 'ترتيب حسب';

  @override
  String get sortNearest => 'الأقرب';

  @override
  String get sortLeastWait => 'أقل انتظار';

  @override
  String get sortTopRated => 'الأعلى تقييماً';

  @override
  String get applyBtn => 'تطبيق';

  @override
  String get resetBtn => 'إعادة تعيين';

  @override
  String get counterOpen => 'الشباك مفتوح';

  @override
  String get queuePaused => 'الطابور متوقف';

  @override
  String get shareTooltip => 'مشاركة';

  @override
  String get bookmarkTooltip => 'حفظ';

  @override
  String get bookmarkSaved => 'أضيفت العيادة إلى المفضلة';

  @override
  String get callTooltip => 'اتصال';

  @override
  String get openMapsHint => 'فتح في الخرائط';

  @override
  String get launchError => 'تعذّر فتح التطبيق';

  @override
  String get liveQueueTitle => 'حالة الطابور مباشرة';

  @override
  String get inConsultation => 'قيد الفحص';

  @override
  String get waitingTile => 'في الانتظار';

  @override
  String get estimatedWait => 'الانتظار المتوقع';

  @override
  String estimatedArrival(String time) {
    return 'الوصول المتوقع $time';
  }

  @override
  String get nextTicketIssued => 'الرقم التالي';

  @override
  String ticketNumberLabel(int number) {
    return 'تذكرة #$number';
  }

  @override
  String get averagePace => 'المعدل المتوسط';

  @override
  String pacePerPatient(String pace) {
    return '$pace / مريض';
  }

  @override
  String get parentsNoticeTitle => 'تنبيه للأولياء';

  @override
  String get parentsNoticeBody =>
      'احضر إلى الشباك قبل دورك بـ 10 دقائق مع الدفتر الصحي.';

  @override
  String get oneTicketTitle => 'تذكرة نشطة واحدة لكل عيادة';

  @override
  String get oneTicketBody => 'يمكنك الإلغاء أو التنازل عن دورك من «تذكرتي».';

  @override
  String takeTicketBtn(int number) {
    return 'احجز تذكرة (رقم #$number)';
  }

  @override
  String get freeNotice => 'مجاني • إشعار برسالة قصيرة ودفع مباشر';

  @override
  String yourNumber(int number) {
    return 'رقمك: #$number';
  }

  @override
  String sheetQueueSummary(int count, String eta) {
    return '$count مريض في الانتظار • $eta';
  }

  @override
  String get confirmBtn => 'تأكيد';

  @override
  String get cancelBtn => 'إلغاء';

  @override
  String get qrInstruction => 'ضع رمز QR الخاص بالعيادة داخل الإطار';

  @override
  String get simulateScanBtn => 'محاكاة المسح';

  @override
  String get cameraUnavailable => 'الكاميرا غير متاحة: استخدم «محاكاة المسح»';

  @override
  String get unknownQr => 'رمز QR غير معروف';

  @override
  String get myTicketTitle => 'تذكرتي';

  @override
  String get nowServing => 'قيد الفحص';

  @override
  String get yourPosition => 'دورك';

  @override
  String get remainingPatients => 'المرضى المتبقون';

  @override
  String get leaveAt => 'وقت المغادرة المقترح';

  @override
  String get imComingBtn => 'أنا قادم (تأكيد الوصول)';

  @override
  String get urgentTitle => 'دورك يقترب!';

  @override
  String get arrivalConfirmedTitle => 'تم تأكيد الحضور';

  @override
  String get profileTitle => 'ملفي الشخصي';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get frenchLang => 'Français';

  @override
  String get arabicLang => 'العربية';

  @override
  String get logoutBtn => 'تسجيل الخروج';

  @override
  String get staffPortalTitle => 'فضاء الأمانة';

  @override
  String get staffQueueTab => 'الطابور';

  @override
  String get staffStatsTab => 'الإحصائيات';

  @override
  String get nextPatientBtn => 'المريض التالي';

  @override
  String get absentBtn => 'غائب';

  @override
  String get priorityBtn => 'أولوية';

  @override
  String get walkInBtn => 'بدون موعد';

  @override
  String get walkinBtn => 'بدون موعد';

  @override
  String get walkinBadge => 'بدون موعد';

  @override
  String get offlineModeLabel => 'وضع عدم الاتصال';

  @override
  String get pendingSyncLabel => 'مزامنة معلّقة';

  @override
  String get syncNowBtn => 'مزامنة';

  @override
  String get pauseQueueBtn => 'إيقاف مؤقت';

  @override
  String get resumeQueueBtn => 'استئناف';

  @override
  String get exitStaffMode => 'الخروج من وضع الأمانة';

  @override
  String get waitingQueueTitle => 'طابور الانتظار';

  @override
  String get emptyQueueLabel => 'لا يوجد مرضى في الانتظار';

  @override
  String get noActivePatientLabel => 'لا يوجد مريض قيد الفحص';

  @override
  String get patientNameLabel => 'اسم المريض';

  @override
  String get specialtyLabel => 'التخصص';

  @override
  String get requiredFieldError => 'حقل إلزامي';

  @override
  String get urgentPrioritySubtitle => 'ينتقل إلى أول الطابور';

  @override
  String get dailyStatsTitle => 'إحصائيات اليوم';

  @override
  String get servedPatientsKpi => 'المرضى المعالجون';

  @override
  String get waitingPatientsKpi => 'المرضى في الانتظار';

  @override
  String get walkInPatientsKpi => 'بدون موعد';

  @override
  String get absentPatientsKpi => 'الغائبون';

  @override
  String get hourlyFlowChartTitle => 'التدفق بالساعة';
}
