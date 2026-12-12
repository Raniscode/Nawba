import '../../../../core/models/return_result.dart';
import '../../../../core/services/preferences_service.dart';
import '../models/user_session.dart';

/// Phone + OTP authentication (simulated: no SMS is really sent).
abstract class AuthRepo {
  Future<ReturnResult> sendOtp(String phone);
  Future<ReturnResult> verifyOtp(String phone, String code);
  Future<void> logout();
  UserSession? currentSession();
}

class AuthRepoImpl implements AuthRepo {
  static final RegExp _phoneDigits = RegExp(r'^\d{9,10}$');
  static final RegExp _otpDigits = RegExp(r'^\d{6}$');

  @override
  Future<ReturnResult> sendOtp(String phone) async {
    if (!_phoneDigits.hasMatch(phone)) {
      return const ReturnResult(
        state: false,
        message: 'Numéro invalide (9 ou 10 chiffres)',
      );
    }
    return const ReturnResult(state: true, message: 'Code envoyé');
  }

  @override
  Future<ReturnResult> verifyOtp(String phone, String code) async {
    if (!_otpDigits.hasMatch(code)) {
      return const ReturnResult(
        state: false,
        message: 'Le code doit contenir 6 chiffres',
      );
    }
    await PreferencesService.instance.setUserPhone(phone);
    return const ReturnResult(state: true, message: 'Connexion réussie');
  }

  @override
  Future<void> logout() => PreferencesService.instance.setUserPhone(null);

  @override
  UserSession? currentSession() {
    final phone = PreferencesService.instance.getUserPhone();
    return phone == null ? null : UserSession(phone: phone);
  }
}
