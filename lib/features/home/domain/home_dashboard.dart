import 'package:flutter/foundation.dart';

import '../../../core/services/app_settings.dart';
import 'home_models.dart';

/// Screen-level state of the Home dashboard.
///
/// Every value has real UI attached and is reachable through
/// [HomeViewModel]; nothing here is decorative.
enum HomeStatus {
  /// First frame while the dashboard source is loading.
  loading,

  /// First launch: the dashboard plus a dismissible welcome panel.
  firstUse,

  /// Normal, fully populated dashboard.
  ready,

  /// Content would require a connection that is not available.
  offline,

  /// The source has nothing to show.
  unavailable,

  /// The source failed; the user is offered a retry.
  error,
}

/// Thrown by a [HomeDashboardSource] whose content needs a connection.
///
/// Part 1 has no network layer, so the local source never throws this; the seam
/// exists so a connectivity-aware source can be dropped in later.
class OfflineException implements Exception {
  const OfflineException();
}

/// The data the Home dashboard renders.
@immutable
class HomeDashboard {
  const HomeDashboard({
    required this.nextPrayer,
    required this.lastRead,
    required this.firstRunPending,
  });

  /// Null until the prayer feature supplies a real value - never invented.
  final NextPrayerInfo? nextPrayer;

  /// Null until the Quran feature stores a real reading position.
  final ContinueReadingInfo? lastRead;

  /// Whether the first-run panel should be shown.
  final bool firstRunPending;
}

/// Contract the dashboard is loaded through, so real sources can be plugged in.
abstract interface class HomeDashboardSource {
  /// Returns the dashboard, or null when there is nothing to show.
  ///
  /// Throws [OfflineException] when the content would need a connection.
  Future<HomeDashboard?> load();
}

/// Part 1 source: purely local, no services to connect yet.
///
/// Prayer and reading positions are deliberately null - the sections render
/// their product-level empty states instead of fabricated data.
class LocalHomeDashboardSource implements HomeDashboardSource {
  const LocalHomeDashboardSource(this._settings);

  final AppSettings _settings;

  @override
  Future<HomeDashboard?> load() async {
    return HomeDashboard(
      nextPrayer: null,
      lastRead: null,
      firstRunPending: _settings.isFirstRunPending,
    );
  }
}
