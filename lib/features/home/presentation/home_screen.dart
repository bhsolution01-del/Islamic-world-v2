import 'package:flutter/material.dart';

import '../../../app/app_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/extensions/build_context_extensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/home_dashboard.dart';
import 'view_models/home_view_model.dart';
import 'widgets/continue_reading_card.dart';
import 'widgets/home_header.dart';
import 'widgets/more_section.dart';
import 'widgets/next_prayer_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/welcome_card.dart';

/// Home - the dashboard of Islamic World.
///
/// Renders one of six [HomeStatus] states, all driven by [HomeViewModel].
/// Sections that need real data show their product-level empty state; nothing
/// is invented.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final AppSettings settings =
        ServiceLocator.instance.get<AppSettings>();
    _viewModel = HomeViewModel(
      source: LocalHomeDashboardSource(settings),
      settings: settings,
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openSettings() {
    Navigator.of(context).pushNamed(AppRoutes.settings);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, _) {
        final HomeDashboard? dashboard = _viewModel.dashboard;

        switch (_viewModel.status) {
          case HomeStatus.loading:
            return const LoadingState();
          case HomeStatus.error:
            return ErrorState(
              onRetry: _viewModel.refresh,
              onOpenSettings: _openSettings,
            );
          case HomeStatus.unavailable:
            return EmptyState(
              icon: Icons.inbox,
              title: context.l10n.stateEmptyTitle,
              message: context.l10n.stateEmptyBody,
            );
          case HomeStatus.offline:
            return OfflineState(onRetry: _viewModel.refresh);
          case HomeStatus.firstUse:
          case HomeStatus.ready:
            return _dashboard(context, dashboard, _viewModel.status);
        }
      },
    );
  }

  Widget _dashboard(
    BuildContext context,
    HomeDashboard? dashboard,
    HomeStatus status,
  ) {
    final AppLocalizations l10n = context.l10n;
    final double horizontal = context.horizontalPadding;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontal,
        AppSpacing.md,
        horizontal,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        HomeHeader(
          now: DateTime.now(),
          onSettingsTap: _openSettings,
        ),
        if (status == HomeStatus.firstUse) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          WelcomeCard(onGetStarted: _viewModel.dismissFirstRun),
        ],
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: l10n.sectionNextPrayer),
        const SizedBox(height: AppSpacing.sm),
        NextPrayerCard(prayer: dashboard?.nextPrayer),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: l10n.sectionContinueReading),
        const SizedBox(height: AppSpacing.sm),
        ContinueReadingCard(entry: dashboard?.lastRead),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: l10n.sectionQuickActions),
        const SizedBox(height: AppSpacing.sm),
        const QuickActions(),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: l10n.sectionMore),
        const SizedBox(height: AppSpacing.sm),
        const MoreSection(),
      ],
    );
  }
}
