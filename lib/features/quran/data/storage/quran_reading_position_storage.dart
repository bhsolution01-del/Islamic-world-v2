import '../../../../core/storage/app_storage.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/models/quran_reading_position.dart';
import '../../domain/models/quran_riwayah.dart';

/// Keys used to persist the Quran reading position in [AppStorage].
abstract final class QuranReadingPositionKeys {
  static const String riwayah = 'quran.reading.riwayah';
  static const String pageNumber = 'quran.reading.page';
}

/// Lightweight helper for reading and writing the Quran reading position.
///
/// Uses the existing [AppStorage] seam (SharedPreferences or in-memory) so no
/// new persistence mechanism is introduced. All reads/writes are asynchronous
/// and never block app startup — the reader restores its position on demand.
class QuranReadingPositionStorage {
  QuranReadingPositionStorage(this._storage);

  final AppStorage _storage;

  /// Reads the saved position, or returns the default (Hafs page 1) when
  /// nothing is stored or the stored values are invalid.
  Future<QuranReadingPosition> read() async {
    final String? riwayahToken = _storage.readString(QuranReadingPositionKeys.riwayah);
    final int? pageNumber = _storage.readString(QuranReadingPositionKeys.pageNumber) != null
        ? int.tryParse(_storage.readString(QuranReadingPositionKeys.pageNumber)!)
        : null;

    if (riwayahToken == null || pageNumber == null) {
      return QuranReadingPosition.initial;
    }

    try {
      final QuranRiwayah riwayah = quranRiwayahFromToken(riwayahToken);
      if (!QuranPageNumbers.isValid(pageNumber)) {
        return QuranReadingPosition.initial;
      }
      return QuranReadingPosition(riwayah: riwayah, pageNumber: pageNumber);
    } on QuranRiwayahException {
      return QuranReadingPosition.initial;
    }
  }

  /// Persists the given position.
  Future<void> write(QuranReadingPosition position) async {
    await Future.wait<void>(<Future<void>>[
      _storage.writeString(
        QuranReadingPositionKeys.riwayah,
        position.riwayah.name,
      ),
      _storage.writeString(
        QuranReadingPositionKeys.pageNumber,
        position.pageNumber.toString(),
      ),
    ]);
  }

  /// Clears the saved position (used for testing or explicit reset).
  Future<void> clear() async {
    await Future.wait<void>(<Future<void>>[
      _storage.remove(QuranReadingPositionKeys.riwayah),
      _storage.remove(QuranReadingPositionKeys.pageNumber),
    ]);
  }
}