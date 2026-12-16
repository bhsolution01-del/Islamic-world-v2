import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/core/services/app_settings.dart';
import 'package:islamic_world/core/storage/in_memory_app_storage.dart';
import 'package:islamic_world/features/home/domain/home_dashboard.dart';
import 'package:islamic_world/features/home/presentation/view_models/home_view_model.dart';

/// Source stub used to exercise every status the dashboard can report.
class _StubSource implements HomeDashboardSource {
  _StubSource({this.result, this.error});

  final HomeDashboard? result;
  final Object? error;

  @override
  Future<HomeDashboard?> load() async {
    final Object? failure = error;
    if (failure != null) {
      throw failure;
    }
    return result;
  }
}

void main() {
  AppSettings newSettings() => AppSettings.fromStorage(InMemoryAppStorage());

  HomeDashboard dashboard({bool firstRunPending = true}) => HomeDashboard(
        nextPrayer: null,
        lastRead: null,
        firstRunPending: firstRunPending,
      );

  test('a fresh install reports the first-use state', () async {
    final HomeViewModel viewModel = HomeViewModel(
      source: _StubSource(result: dashboard()),
      settings: newSettings(),
    );

    await viewModel.load();

    expect(viewModel.status, HomeStatus.firstUse);
    expect(viewModel.dashboard, isNotNull);
  });

  test('after first run the dashboard reports ready', () async {
    final AppSettings settings = newSettings();
    await settings.completeFirstRun();
    final HomeViewModel viewModel = HomeViewModel(
      source: _StubSource(result: dashboard(firstRunPending: false)),
      settings: settings,
    );

    await viewModel.load();

    expect(viewModel.status, HomeStatus.ready);
  });

  test('a source with nothing to show reports unavailable', () async {
    final HomeViewModel viewModel = HomeViewModel(
      source: _StubSource(result: null),
      settings: newSettings(),
    );

    await viewModel.load();

    expect(viewModel.status, HomeStatus.unavailable);
    expect(viewModel.dashboard, isNull);
  });

  test('a failing source reports error without leaking internals', () async {
    final HomeViewModel viewModel = HomeViewModel(
      source: _StubSource(error: Exception('private detail')),
      settings: newSettings(),
    );

    await viewModel.load();

    expect(viewModel.status, HomeStatus.error);
    expect(viewModel.dashboard, isNull);
  });

  test('a source that needs a connection reports offline', () async {
    final HomeViewModel viewModel = HomeViewModel(
      source: _StubSource(error: const OfflineException()),
      settings: newSettings(),
    );

    await viewModel.load();

    expect(viewModel.status, HomeStatus.offline);
  });

  test('refresh recovers once the source succeeds again', () async {
    final _RecoverableSource source = _RecoverableSource();
    final HomeViewModel viewModel = HomeViewModel(
      source: source,
      settings: newSettings(),
    );

    await viewModel.load();
    expect(viewModel.status, HomeStatus.error);

    source.failing = false;
    await viewModel.refresh();

    expect(viewModel.status, HomeStatus.firstUse);
  });

  test('completing first run moves the dashboard to ready', () async {
    final AppSettings settings = newSettings();
    final HomeViewModel viewModel = HomeViewModel(
      source: _StubSource(result: dashboard()),
      settings: settings,
    );
    await viewModel.load();
    expect(viewModel.status, HomeStatus.firstUse);

    await viewModel.dismissFirstRun();

    expect(viewModel.status, HomeStatus.ready);
    expect(settings.isFirstRunPending, isFalse);
  });
}

/// Source that fails until [failing] is cleared, to model a transient fault.
class _RecoverableSource implements HomeDashboardSource {
  bool failing = true;

  @override
  Future<HomeDashboard?> load() async {
    if (failing) {
      throw Exception('temporary failure');
    }
    return HomeDashboard(
      nextPrayer: null,
      lastRead: null,
      firstRunPending: true,
    );
  }
}
