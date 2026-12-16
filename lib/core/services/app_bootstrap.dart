import '../../features/quran/data/datasources/local_quran_data_source.dart';
import '../../features/quran/data/datasources/quran_dataset_locator.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../storage/app_storage.dart';
import '../storage/in_memory_app_storage.dart';
import '../storage/shared_prefs_app_storage.dart';
import 'app_settings.dart';
import 'service_locator.dart';

/// Outcome of [AppBootstrap.initialize].
enum AppBootstrapStatus {
  /// Local persistence opened successfully - preferences survive restarts.
  ready,

  /// Local persistence could not be opened; the app runs with volatile
  /// preferences. The shell still works, it simply forgets settings on exit.
  degraded,
}

/// One-time application initialisation.
///
/// Runs once before `runApp`, so the splash screen never has to stall waiting
/// for startup work and there is no artificial delay.
abstract final class AppBootstrap {
  static bool _initialized = false;
  static AppBootstrapStatus _status = AppBootstrapStatus.ready;

  /// The result of the most recent initialisation.
  static AppBootstrapStatus get status => _status;

  /// Registers long-lived services. Safe to call more than once.
  static Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final SharedPrefsAppStorage? persistent =
        await SharedPrefsAppStorage.tryOpen();
    final AppStorage storage = persistent ?? InMemoryAppStorage();
    await storage.initialize();

    final ServiceLocator locator = ServiceLocator.instance;
    locator.register<AppStorage>(storage);
    locator.register<AppSettings>(AppSettings.fromStorage(storage));
    _registerQuranRepository(locator);

    _status = persistent == null
        ? AppBootstrapStatus.degraded
        : AppBootstrapStatus.ready;
    _initialized = true;
  }

  /// Registers the Quran repository when the canonical dataset is reachable.
  ///
  /// Part 2B does not bundle `quran/` as an asset, so this resolves the
  /// project-root dataset on development machines and CI only. Where the
  /// dataset is absent nothing is registered, and `QuranSvgPage` reports an
  /// explicit "unsupported source" error instead of a misleading
  /// missing-page error. Packaging the dataset is a later part.
  static void _registerQuranRepository(ServiceLocator locator) {
    if (locator.isRegistered<QuranRepository>()) {
      return;
    }
    final String? root = QuranDatasetLocator.resolveRootPath();
    if (root == null) {
      return;
    }
    locator.register<QuranRepository>(
      QuranRepositoryImpl(
        dataSource: LocalQuranDataSource(quranRootPath: root),
      ),
    );
  }
}
