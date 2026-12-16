import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/core/storage/in_memory_app_storage.dart';
import 'package:islamic_world/features/quran/data/storage/quran_reading_position_storage.dart';
import 'package:islamic_world/features/quran/domain/models/quran_reading_position.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';

void main() {
  group('QuranReadingPositionStorage', () {
    late InMemoryAppStorage storage;
    late QuranReadingPositionStorage positionStorage;

    setUp(() {
      storage = InMemoryAppStorage();
      positionStorage = QuranReadingPositionStorage(storage);
    });

    test('returns initial position when nothing is stored', () async {
      final QuranReadingPosition position = await positionStorage.read();

      expect(position, equals(QuranReadingPosition.initial));
    });

    test('writes and reads position correctly', () async {
      const QuranReadingPosition position = QuranReadingPosition(
        riwayah: QuranRiwayah.warsh,
        pageNumber: 125,
      );

      await positionStorage.write(position);
      final QuranReadingPosition read = await positionStorage.read();

      expect(read, equals(position));
    });

    test('persists Hafs page correctly', () async {
      const QuranReadingPosition position = QuranReadingPosition(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 300,
      );

      await positionStorage.write(position);
      final QuranReadingPosition read = await positionStorage.read();

      expect(read.riwayah, equals(QuranRiwayah.hafs));
      expect(read.pageNumber, equals(300));
    });

    test('persists Warsh page correctly', () async {
      const QuranReadingPosition position = QuranReadingPosition(
        riwayah: QuranRiwayah.warsh,
        pageNumber: 604,
      );

      await positionStorage.write(position);
      final QuranReadingPosition read = await positionStorage.read();

      expect(read.riwayah, equals(QuranRiwayah.warsh));
      expect(read.pageNumber, equals(604));
    });

    test('clears position', () async {
      const QuranReadingPosition position = QuranReadingPosition(
        riwayah: QuranRiwayah.warsh,
        pageNumber: 125,
      );

      await positionStorage.write(position);
      await positionStorage.clear();

      final QuranReadingPosition read = await positionStorage.read();
      expect(read, equals(QuranReadingPosition.initial));
    });

    test('rejects invalid page number from storage', () async {
      await storage.writeString('quran.reading.riwayah', 'hafs');
      await storage.writeString('quran.reading.page', '999');

      final QuranReadingPosition read = await positionStorage.read();
      expect(read, equals(QuranReadingPosition.initial));
    });

    test('rejects invalid riwayah from storage', () async {
      await storage.writeString('quran.reading.riwayah', 'invalid');
      await storage.writeString('quran.reading.page', '1');

      final QuranReadingPosition read = await positionStorage.read();
      expect(read, equals(QuranReadingPosition.initial));
    });

    test('rejects page 0 from storage', () async {
      await storage.writeString('quran.reading.riwayah', 'hafs');
      await storage.writeString('quran.reading.page', '0');

      final QuranReadingPosition read = await positionStorage.read();
      expect(read, equals(QuranReadingPosition.initial));
    });

    test('handles missing page key gracefully', () async {
      await storage.writeString('quran.reading.riwayah', 'hafs');
      // page key missing

      final QuranReadingPosition read = await positionStorage.read();
      expect(read, equals(QuranReadingPosition.initial));
    });

    test('handles missing riwayah key gracefully', () async {
      await storage.writeString('quran.reading.page', '1');
      // riwayah key missing

      final QuranReadingPosition read = await positionStorage.read();
      expect(read, equals(QuranReadingPosition.initial));
    });
  });
}