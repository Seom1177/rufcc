import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:equatable/equatable.dart';

part 'language_state.dart';

class LanguageCubit extends HydratedCubit<LanguageState> {
  LanguageCubit() : super(const LanguageState());

  void loadSettings({required String systemLanguage}) {
    // If the user hasn't explicitly set a language, use the system language
    if (state.isSystem) {
      emit(state.copyWith(language: systemLanguage, isSystem: true));
    }
  }

  void setLanguage({required String language, required bool isSystem}) {
    emit(state.copyWith(language: language, isSystem: isSystem));
  }

  @override
  LanguageState? fromJson(Map<String, dynamic> json) {
    return LanguageState(
      language: json['l10n_language'] as String? ?? 'en',
      isSystem: json['l10n_isSystem'] as bool? ?? true,
    );
  }

  @override
  Map<String, dynamic>? toJson(LanguageState state) {
    return {'l10n_language': state.language, 'l10n_isSystem': state.isSystem};
  }
}
