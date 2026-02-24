import 'package:flutter/material.dart';

class L10n {
  static final all = [const Locale('en'), const Locale('es')];
}

String getLanguageName(String code) {
  switch (code) {
    case 'en':
      return 'English';
    case 'es':
      return 'Español';
    default:
      return 'English';
  }
}
