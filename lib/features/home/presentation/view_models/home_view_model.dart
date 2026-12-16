import 'package:flutter/foundation.dart';

import '../../../../core/services/app_settings.dart';
import '../../domain/home_dashboard.dart';

/// Drives the Home dashboard: holds its [HomeStatus], loads the data and
/// exposes the two user actions the dashboard can perform.
///
/// Deliberately a plain [ChangeNotifier] - the shell needs no larger
/// state-management architecture.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required HomeDashboardSource source,
    required AppSettings settings,
  })  : _source = source,
        _settings = settings;

  final HomeDashboardSource _source;
  final AppSettings _settings;

  HomeStatus _status = HomeStatus.loading;
  HomeDashboard? _dashboard;

  HomeStatus get status => _status;
  HomeDashboard? get dashboard => _dashboard;

  /// Loads the dashboard, mapping every outcome to a [HomeStatus].
  Future<void> load() async {
    _status = HomeStatus.loading;
    notifyListeners();

    try {
      final HomeDashboard? data = await _source.load();
      if (data == null) {
        _dashboard = null;
        _status = HomeStatus.unavailable;
      } else {
        _dashboard = data;
        _status =
            data.firstRunPending ? HomeStatus.firstUse : HomeStatus.ready;
      }
    } on OfflineException {
      _dashboard = null;
      _status = HomeStatus.offline;
    } catch (_) {
      // Never surfaces internals to the user - the UI shows a calm error state.
      _dashboard = null;
      _status = HomeStatus.error;
    }

    notifyListeners();
  }

  /// Re-runs [load]; bound to pull-to-refresh and retry actions.
  Future<void> refresh() => load();

  /// Completes the first-run experience persistently and reloads the dashboard.
  Future<void> dismissFirstRun() async {
    await _settings.completeFirstRun();
    await load();
  }
}
