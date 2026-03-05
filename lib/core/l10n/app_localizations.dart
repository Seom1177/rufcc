import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// The language of the app
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get language_name;

  /// The title of the app
  ///
  /// In en, this message translates to:
  /// **'Rufcc'**
  String get app_title;

  /// The title of the home screen
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get screen_home;

  /// The title of the gpu settings screen
  ///
  /// In en, this message translates to:
  /// **'Gpu settings'**
  String get screen_gpu_settings;

  /// The title of the app settings screen
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get screen_app_settings;

  /// The title of the about screen
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get screen_about;

  /// The title of the arura sync screen
  ///
  /// In en, this message translates to:
  /// **'Arura sync'**
  String get screen_arura_sync;

  /// The title of the fan curves screen
  ///
  /// In en, this message translates to:
  /// **'Fan curves'**
  String get fan_curve_screen_title;

  /// Label for the CPU fan profile section
  ///
  /// In en, this message translates to:
  /// **'CPU Fan profile'**
  String get fan_curve_title_cpu;

  /// Label for the Mid fan profile section
  ///
  /// In en, this message translates to:
  /// **'Mid Fan profile'**
  String get fan_curve_title_mid;

  /// Label for the GPU fan profile section
  ///
  /// In en, this message translates to:
  /// **'GPU Fan profile'**
  String get fan_curve_title_gpu;

  /// Label for the all profiles section
  ///
  /// In en, this message translates to:
  /// **'All profiles'**
  String get fan_curve_title_all;

  /// Simple label for CPU fan
  ///
  /// In en, this message translates to:
  /// **'CPU'**
  String get fan_curve_label_cpu;

  /// Simple label for Mid fan
  ///
  /// In en, this message translates to:
  /// **'Mid'**
  String get fan_curve_label_mid;

  /// Simple label for GPU fan
  ///
  /// In en, this message translates to:
  /// **'GPU'**
  String get fan_curve_label_gpu;

  /// Simple label for all fans
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fan_curve_label_all;

  /// Label for the checkbox to enable multi fan view mode
  ///
  /// In en, this message translates to:
  /// **'Enable multi fan view mode'**
  String get fan_curve_checkbox_multi_view;

  /// Label for the button to reset fan curves to factory defaults
  ///
  /// In en, this message translates to:
  /// **'Factory Defaults'**
  String get fan_curve_button_factory_defaults;

  /// The title of the power screen
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get screen_power;

  /// The title of the anime matrix screen
  ///
  /// In en, this message translates to:
  /// **'Anime Matrix'**
  String get screen_anime_matrix;

  /// The title of the armoury screen
  ///
  /// In en, this message translates to:
  /// **'Armoury'**
  String get screen_armoury;

  /// The title of the app appearance section
  ///
  /// In en, this message translates to:
  /// **'App appearance'**
  String get app_setting_app_appearance;

  /// The label of the theme selector
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get app_setting_select_theme_label;

  /// System option of the theme selector
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// Light option of the theme selector
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// Dark option of the theme selector
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// The label of the accent color selector
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get app_setting_select_accent_color_label;

  /// The label of the language selector
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get app_setting_select_language_label;

  /// The label of the systray selector
  ///
  /// In en, this message translates to:
  /// **'Systray'**
  String get app_setting_systray_label;

  /// The title of the hardware overview section
  ///
  /// In en, this message translates to:
  /// **'Hardware overview'**
  String get hardware_overview;

  /// The label of the board name
  ///
  /// In en, this message translates to:
  /// **'Board name'**
  String get board_name;

  /// The label of the bios version
  ///
  /// In en, this message translates to:
  /// **'Bios version'**
  String get bios_version;

  /// The label of the os name
  ///
  /// In en, this message translates to:
  /// **'Os name'**
  String get os_name;

  /// The label of the os version
  ///
  /// In en, this message translates to:
  /// **'Os version'**
  String get os_version;

  /// The label of the session type
  ///
  /// In en, this message translates to:
  /// **'Session type'**
  String get session_type;

  /// The label of the general section
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// The label of the asus features section
  ///
  /// In en, this message translates to:
  /// **'ASUS Features'**
  String get asus_features;

  /// The label of the app related section
  ///
  /// In en, this message translates to:
  /// **'App related'**
  String get app_related;

  /// The label of the power settings section
  ///
  /// In en, this message translates to:
  /// **'Power settings'**
  String get power_settings_label;

  /// The label of the battery charge limit
  ///
  /// In en, this message translates to:
  /// **'Battery charge limit'**
  String get power_settings_label_battery_charge_limit;

  /// The label of the platform profile
  ///
  /// In en, this message translates to:
  /// **'Platform profile'**
  String get power_settings_label_platform_profile;

  /// The label of the platform profile performance
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get power_settings_platform_profile_performance;

  /// The label of the platform profile balanced
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get power_settings_platform_profile_balanced;

  /// The label of the platform profile low power
  ///
  /// In en, this message translates to:
  /// **'Low power'**
  String get power_settings_platform_profile_low_power;

  /// The label of the Energy Performance Preference (EPP) policy
  ///
  /// In en, this message translates to:
  /// **'Energy Performance Preference (EPP) policy'**
  String get power_settings_title_epp_policy;

  /// The label of the EPP Policy status
  ///
  /// In en, this message translates to:
  /// **'EPP Policy status'**
  String get power_settings_label_epp_policy;

  /// The label of the EPP policy for performance
  ///
  /// In en, this message translates to:
  /// **'EPP policy for performance'**
  String get power_settings_label_epp_policy_performance;

  /// The label of the EPP policy for balanced
  ///
  /// In en, this message translates to:
  /// **'EPP policy for balanced'**
  String get power_settings_label_epp_policy_balanced;

  /// The label of the EPP policy for low power
  ///
  /// In en, this message translates to:
  /// **'EPP policy for low power'**
  String get power_settings_label_epp_policy_low_power;

  /// The label of the throttle policy for power state
  ///
  /// In en, this message translates to:
  /// **'Throttle policy for power state'**
  String get power_settings_title_throttle_policy;

  /// The label of the throttle policy on AC
  ///
  /// In en, this message translates to:
  /// **'Throttle policy on AC'**
  String get power_settings_label_throttle_policy_on_ac;

  /// The label of the throttle policy on battery
  ///
  /// In en, this message translates to:
  /// **'Throttle policy on battery'**
  String get power_settings_label_throttle_policy_on_battery;

  /// Label for the 'Show' menu item in the system tray
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get tray_show;

  /// Label for the 'Exit' menu item in the system tray
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get tray_exit;

  /// Label for the 'Not supported'
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get not_supported;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
