import 'package:flutter/widgets.dart';

/// Localisation foundation for Islamic World.
///
/// Part 0 ships English only, but the [LocalizationsDelegate] plumbing is in
/// place so additional locales can be added later without touching any screen:
/// introduce a translation map keyed by language code and return it from the
/// delegate.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? instance =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(instance != null, 'AppLocalizations delegate is not installed.');
    return instance!;
  }

  // Brand ---------------------------------------------------------------------
  String get appTitle => 'Islamic World';
  String get appTagline => 'Your daily companion for prayer and Quran';

  // Navigation ----------------------------------------------------------------
  String get navHome => 'Home';
  String get navQuran => 'Quran';
  String get navPrayer => 'Prayer';
  String get navQibla => 'Qibla';
  String get navTasbih => 'Tasbih';

  // Greetings -----------------------------------------------------------------
  String greetingFor(DateTime time) {
    final int hour = time.hour;
    if (hour < 5) {
      return 'Peaceful night';
    }
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    if (hour < 20) {
      return 'Good evening';
    }
    return 'Good evening';
  }

  // Home sections -------------------------------------------------------------
  String get homeSubtitle => 'Continue your journey with the Quran';
  String get sectionNextPrayer => 'Next prayer';
  String get sectionContinueReading => 'Continue reading';
  String get sectionQuickActions => 'Quick actions';
  String get sectionMore => 'More';

  String get nextPrayerPendingTitle => 'Prayer times not set up yet';
  String get nextPrayerPendingBody =>
      'Choose your location and prayer preferences and the next prayer will be '
      'shown here.';
  String get continueReadingPendingTitle => 'Start your first reading session';
  String get continueReadingPendingBody =>
      'Open the Quran and your position will be saved automatically, so you can '
      'pick up right where you left off.';

  // First run -----------------------------------------------------------------
  String get welcomeTitle => 'Welcome to Islamic World';
  String get welcomeBody =>
      'A calm place for the Quran, your prayers and your dhikr - working '
      'entirely on this device, with no account and no internet connection '
      'required.';
  String get actionGetStarted => 'Get started';

  // Quick actions -------------------------------------------------------------
  String get actionQuran => 'Read Quran';
  String get actionPrayer => 'Prayer';
  String get actionQibla => 'Qibla';
  String get actionTasbih => 'Tasbih';
  String get actionBookmarks => 'Bookmarks';
  String get actionAudio => 'Recitations';
  String get actionDownloads => 'Downloads';
  String get actionNotifications => 'Reminders';
  String get actionSettings => 'Settings';

  // Feature descriptions ------------------------------------------------------
  String get quranFeatureDescription =>
      'The Mushaf in the Hafs and Warsh transmissions, available to read '
      'offline.';
  String get prayerFeatureDescription =>
      'Your daily prayer times, calculated on this device from your location.';
  String get qiblaFeatureDescription =>
      'The direction of the Kaaba, guided by your device sensors.';
  String get tasbihFeatureDescription =>
      'A dhikr counter with collections and progress kept on this device.';
  String get audioFeatureDescription =>
      'Offline recitations and their playback controls.';
  String get bookmarksFeatureDescription =>
      'Saved ayahs, surahs and reading positions.';
  String get downloadsFeatureDescription =>
      'Everything you have saved for offline use.';
  String get notificationsFeatureDescription =>
      'Reminders for prayer and reading.';
  String get settingsFeatureDescription =>
      'Appearance, reading, prayer and notification preferences.';

  // Settings ------------------------------------------------------------------
  String get sectionAppearance => 'Appearance';
  String get sectionQuran => 'Quran';
  String get sectionPrayer => 'Prayer';
  String get sectionNotificationSettings => 'Notifications';
  String get sectionAudio => 'Audio';
  String get sectionGeneral => 'General';

  String get settingsTheme => 'Theme';
  String get settingsThemeHint =>
      'Choose how Islamic World looks. Your choice is saved on this device.';
  String get themeSystem => 'System';
  String get themeLight => 'Light';
  String get themeDark => 'Dark';

  String get settingRiwayah => 'Riwayah';
  String get settingRiwayahSubtitle => 'The transmission you read in';
  String get settingReadingSettings => 'Reading settings';
  String get settingReadingSettingsSubtitle =>
      'Page layout, translation and text size';

  String get settingPrayerSettings => 'Prayer settings';
  String get settingPrayerSettingsSubtitle =>
      'Calculation method and adjustments';
  String get settingLocation => 'Location';
  String get settingLocationSubtitle => 'Where prayer times are calculated for';

  String get settingNotifications => 'Notification settings';
  String get settingNotificationsSubtitle =>
      'What you are reminded about and when';
  String get settingAudio => 'Audio settings';
  String get settingAudioSubtitle => 'Reciter and playback preferences';

  String get settingLanguage => 'Language';
  String get settingLanguageValue => 'English';
  String get settingAbout => 'About';
  String get settingAboutSubtitle => 'Version and credits';
  String get settingHelp => 'Help';
  String get settingHelpSubtitle => 'How to get the most from the app';

  // About / Help ---------------------------------------------------------------
  String get aboutTitle => 'About Islamic World';
  String get aboutBody =>
      'Islamic World is a calm, offline-first companion for the Quran, prayer '
      'and dhikr. Everything you read, save or set is stored on this device - '
      'there is no account, no tracking and no internet connection required.';
  String get aboutEnvironmentTitle => 'Offline by design';
  String get aboutEnvironmentBody =>
      'The full Mushaf is bundled with the app, so it opens instantly and works '
      'with aeroplane mode on.';

  String get helpTitle => 'Help';
  String get helpBody =>
      'Use the bar at the bottom to move between Home, Quran, Prayer, Qibla and '
      'Tasbih. Everything else - recitations, bookmarks, downloads and '
      'preferences - is under More and in Settings.';
  String get helpAppearanceTitle => 'Changing the look';
  String get helpAppearanceBody =>
      'Settings › Appearance lets you switch between light, dark and the system '
      'theme. Your choice is remembered.';
  String get helpStorageTitle => 'Your data';
  String get helpStorageBody =>
      'Nothing is uploaded. Clearing the app data on your device resets your '
      'preferences.';

  // Actions ---------------------------------------------------------------------
  String get actionOpenSettings => 'Open Settings';
  String get actionGoBack => 'Go back';
  String get actionHome => 'Go to Home';
  String get actionReadQuran => 'Open Quran';

  // Error page ------------------------------------------------------------------
  String get errorPageTitle => 'This page could not be found';
  String get errorPageBody =>
      'The address you followed is not part of Islamic World.';

  // Formatting helpers --------------------------------------------------------

  /// Human-readable countdown, e.g. "in 2h 15m" or "in 42 min".
  String remainingTime(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return 'in ${hours}h ${minutes}m';
    }
    return 'in $minutes min';
  }

  /// Reading position summary, e.g. "Ayah 5 · Page 3".
  String readingPosition(int ayahNumber, int pageNumber) {
    return 'Ayah $ayahNumber · Page $pageNumber';
  }

  // States --------------------------------------------------------------------
  String get stateLoading => 'Loading';
  String get stateEmptyTitle => 'Nothing here yet';
  String get stateEmptyBody =>
      'This area will populate once its data source is connected.';
  String get stateOfflineTitle => 'You are offline';
  String get stateOfflineBody =>
      'Islamic World works without a connection. Anything saved to this device '
      'is still available.';
  String get stateErrorTitle => 'Something went wrong';
  String get stateErrorBody =>
      'Islamic World could not load this right now. Your saved data is safe.';
  String get actionRetry => 'Try again';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((Locale supported) => supported.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Convenience accessor: `context.l10n.appTitle`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
