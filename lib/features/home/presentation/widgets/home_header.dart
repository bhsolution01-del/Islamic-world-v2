import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/brand_mark.dart';

/// Greeting, current date and the settings entry point at the top of Home.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.now,
    required this.onSettingsTap,
  });

  /// Current date/time. Supplied by the screen so the widget stays pure.
  final DateTime now;

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: context.palette.divider),
          ),
          child: const Center(child: BrandMark(size: 26, strokeWidth: 1.4)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  l10n.greetingFor(now),
                  style: context.textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormatters.fullDate(now),
                style: context.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: Icons.settings,
          tooltip: l10n.actionSettings,
          filled: true,
          onPressed: onSettingsTap,
        ),
      ],
    );
  }
}
