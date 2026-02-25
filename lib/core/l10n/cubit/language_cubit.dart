import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(const LanguageState());

  Future<void> loadSettings({required String systemLanguage}) async {
    final prefs = SharedPreferencesAsync();
    final languageSelected =
        await prefs.getString('language') ?? systemLanguage;
    final isSystem = await prefs.getBool('isSystem') ?? true;

    emit(state.copyWith(language: languageSelected, isSystem: isSystem));
  }

  Future<void> setLanguage({
    required String language,
    required bool isSystem,
  }) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString('language', language);
    await prefs.setBool('isSystem', isSystem);
    emit(state.copyWith(language: language, isSystem: isSystem));
  }
}
