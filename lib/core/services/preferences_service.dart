import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Typed wrapper around SharedPreferences (session, locale, staff flags).
///
/// Call `await PreferencesService.init()` once at startup, then use
/// `PreferencesService.instance` synchronously anywhere.
class PreferencesService {
  PreferencesService._(this._prefs);

  static PreferencesService? _instance;

  static PreferencesService get instance {
    final i = _instance;
    if (i == null) {
      throw StateError('PreferencesService.init() must be awaited first');
    }
    return i;
  }

  static Future<void> init() async {
    _instance = PreferencesService._(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  static const _kLocale = 'locale_code';
  static const _kUserPhone = 'user_phone';
  static const _kStaffOffline = 'staff_offline_mode';
  static const _kFcmToken = 'fcm_token';

  String getLocaleCode() =>
      _prefs.getString(_kLocale) ?? AppConstants.defaultLocale;

  Future<void> setLocaleCode(String code) => _prefs.setString(_kLocale, code);

  String? getUserPhone() => _prefs.getString(_kUserPhone);

  Future<void> setUserPhone(String? phone) async {
    if (phone == null) {
      await _prefs.remove(_kUserPhone);
    } else {
      await _prefs.setString(_kUserPhone, phone);
    }
  }

  bool getStaffOfflineMode() => _prefs.getBool(_kStaffOffline) ?? false;

  Future<void> setStaffOfflineMode(bool val) =>
      _prefs.setBool(_kStaffOffline, val);

  String? getFcmToken() => _prefs.getString(_kFcmToken);

  Future<void> setFcmToken(String token) => _prefs.setString(_kFcmToken, token);
}
