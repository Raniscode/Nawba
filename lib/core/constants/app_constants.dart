/// App-wide constants shared by every feature.
class AppConstants {
  AppConstants._();

  static const String dbName = 'nawba.db';
  static const int dbVersion = 1;

  static const String defaultLocale = 'fr';
  static const List<String> supportedLocales = ['fr', 'ar'];

  /// Android notification channel used for the urgent queue alert.
  static const String urgentChannelId = 'nawba_urgent_channel';
  static const String urgentChannelName = 'Alertes urgentes';
  static const String urgentChannelDescription =
      'Notification quand votre tour approche';

  /// QR payload prefix: `nawba://clinic/<clinicId>`.
  static const String clinicQrPrefix = 'nawba://clinic/';

  /// Supabase request timeout before falling back to the local cache.
  static const Duration networkTimeout = Duration(seconds: 6);
}
