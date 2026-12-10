import 'package:equatable/equatable.dart';

/// Logged-in patient session (persisted as the phone in SharedPreferences).
class UserSession extends Equatable {
  const UserSession({required this.phone});

  /// Local phone digits, e.g. "0550123456".
  final String phone;

  @override
  List<Object?> get props => [phone];
}
