part of 'language_cubit.dart';

class LanguageState extends Equatable {
  const LanguageState({this.language = 'en', this.isSystem = true});
  final String language;
  final bool isSystem;

  LanguageState copyWith({String? language, bool? isSystem}) {
    return LanguageState(
      language: language ?? this.language,
      isSystem: isSystem ?? this.isSystem,
    );
  }

  @override
  List<Object> get props => [language, isSystem];
}
