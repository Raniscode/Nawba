import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_constants.dart';
import 'preferences_service.dart';

/// Current app language: `Locale('fr')` (default) or `Locale('ar')` (RTL).
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(Locale(PreferencesService.instance.getLocaleCode()));

  Future<void> setLocale(String languageCode) async {
    if (!AppConstants.supportedLocales.contains(languageCode)) return;
    await PreferencesService.instance.setLocaleCode(languageCode);
    emit(Locale(languageCode));
  }
}
