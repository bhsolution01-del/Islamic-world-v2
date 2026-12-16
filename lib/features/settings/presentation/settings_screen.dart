import 'package:flutter/material.dart';

import '../../../app/app_router.dart';
import '../../../app/app_scope.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/extensions/build_context_extensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/settings_section.dart';
import '../../../core/widgets/settings_tile.dart';
import '../../../core/widgets/theme_selector.dart';

/// Settings foundation.
///
/// Appearance, language, About and Help are live. Rows for Quran, Prayer,
/// Notifications and Audio are informational entries: they describe what the
/// setting controls without offering an interaction that does not exist yet,
/// so the engine work stays in its own dedicated part.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppSettings settings = AppScope.of(context);

    return Scaffold(
      appBar: AppTopBar(title: l10n.actionSettings),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.horizontalPadding,
          AppSpacing.md,
          context.horizontalPadding,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          SettingsSection(
            title: l10n.sectionAppearance,
            children: <Widget>[_AppearanceControl(settings: settings)],
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingsSection(
            title: l10n.sectionQuran,
            children: <Widget>[
              SettingsTile(
                icon: Icons.menu_book,
                title: l10n.settingRiwayah,
                subtitle: l10n.settingRiwayahSubtitle,
              ),
              SettingsTile(
                icon: Icons.text_fields,
                title: l10n.settingReadingSettings,
                subtitle: l10n.settingReadingSettingsSubtitle,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingsSection(
            title: l10n.sectionPrayer,
            children: <Widget>[
              SettingsTile(
                icon: Icons.calculate,
                title: l10n.settingPrayerSettings,
                subtitle: l10n.settingPrayerSettingsSubtitle,
              ),
              SettingsTile(
                icon: Icons.location_on,
                title: l10n.settingLocation,
                subtitle: l10n.settingLocationSubtitle,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingsSection(
            title: l10n.sectionNotificationSettings,
            children: <Widget>[
              SettingsTile(
                icon: Icons.notifications_none,
                title: l10n.settingNotifications,
                subtitle: l10n.settingNotificationsSubtitle,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingsSection(
            title: l10n.sectionAudio,
            children: <Widget>[
              SettingsTile(
                icon: Icons.graphic_eq,
                title: l10n.settingAudio,
                subtitle: l10n.settingAudioSubtitle,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SettingsSection(
            title: l10n.sectionGeneral,
            children: <Widget>[
              SettingsTile(
                icon: Icons.language,
                title: l10n.settingLanguage,
                value: l10n.settingLanguageValue,
              ),
              SettingsTile(
                icon: Icons.info_outline,
                title: l10n.settingAbout,
                subtitle: l10n.settingAboutSubtitle,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
              ),
              SettingsTile(
                icon: Icons.help_outline,
                title: l10n.settingHelp,
                subtitle: l10n.settingHelpSubtitle,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.help),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Theme row: label, hint and the live Light / Dark / System selector.
class _AppearanceControl extends StatelessWidget {
  const _AppearanceControl({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(l10n.settingsTheme, style: context.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.settingsThemeHint,
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          ThemeSelector(
            value: settings.themeMode,
            onChanged: (ThemeMode mode) => settings.setThemeMode(mode),
          ),
        ],
      ),
    );
  }
}
