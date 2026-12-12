import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../core/models/return_result.dart';
import '../data/repositories/auth_repo.dart';
import 'auth_state.dart';

/// Login flow: phone -> OTP -> authenticated (session persisted).
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial()) {
    final session = _repo.currentSession();
    if (session != null) emit(AuthAuthenticated(session.phone));
  }

  final AuthRepo _repo = GetIt.I<AuthRepo>();

  Future<ReturnResult> sendOtp(String phone) async {
    emit(const AuthLoading());
    final res = await _repo.sendOtp(phone);
    emit(res.state ? AuthCodeSent(phone) : AuthError(res.message));
    return res;
  }

  Future<ReturnResult> verifyOtp(String phone, String code) async {
    emit(const AuthLoading());
    final res = await _repo.verifyOtp(phone, code);
    emit(res.state ? AuthAuthenticated(phone) : AuthError(res.message));
    return res;
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(const AuthInitial());
  }
}
