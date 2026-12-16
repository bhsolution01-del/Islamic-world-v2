import 'package:flutter/material.dart';

import '../constants/app_palette.dart';
import '../constants/app_radius.dart';
import '../constants/app_sizes.dart';
import '../constants/app_typography.dart';
import '../extensions/build_context_extensions.dart';
import '../localization/app_localizations.dart';

/// Light / Dark / System selector.
///
/// Writes straight through to the app settings, so the change is visible
/// immediately and persists across restarts. Implemented with Material 3's
/// [SegmentedButton] because it gives a clearly marked selected state, a
/// comfortable touch target and correct semantics for free.
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key, required this.value, required this.onChanged});

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = context.palette;

    return SegmentedButton<ThemeMode>(
      segments: <ButtonSegment<ThemeMode>>[
        ButtonSegment<ThemeMode>(
          value: ThemeMode.system,
          label: Text(l10n.themeSystem),
          icon: const Icon(Icons.brightness_auto),
        ),
        ButtonSegment<ThemeMode>(
          value: ThemeMode.light,
          label: Text(l10n.themeLight),
          icon: const Icon(Icons.light_mode),
        ),
        ButtonSegment<ThemeMode>(
          value: ThemeMode.dark,
          label: Text(l10n.themeDark),
          icon: const Icon(Icons.dark_mode),
        ),
      ],
      selected: <ThemeMode>{value},
      onSelectionChanged: (Set<ThemeMode> next) => onChanged(next.first),
      showSelectedIcon: false,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? palette.primary
              : palette.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? palette.onPrimary
              : palette.textMuted,
        ),
        side: WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: palette.divider),
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
        ),
        textStyle: WidgetStatePropertyAll<TextStyle>(
          context.textTheme.labelMedium ?? AppTypography.labelMedium,
        ),
        // Guarantees the 48 dp accessibility touch target.
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(0, AppSizes.minTouchTarget),
        ),
      ),
    );
  }
}
