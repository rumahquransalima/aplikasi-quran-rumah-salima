import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/features/guide/data/guide_progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GuideProgressStore', () {
    test('menyimpan bab selesai per user', () async {
      final store = GuideProgressStore();

      expect(await store.loadCompleted('user-1'), isEmpty);

      await store.saveCompleted('user-1', {'bab-2', 'bab-1'});

      expect(await store.loadCompleted('user-1'), {'bab-1', 'bab-2'});
      expect(await store.loadCompleted('user-2'), isEmpty);
    });

    test('menimpa daftar bab selesai saat disimpan ulang', () async {
      final store = GuideProgressStore();

      await store.saveCompleted('user-1', {'bab-1', 'bab-2'});
      await store.saveCompleted('user-1', {'bab-1'});

      expect(await store.loadCompleted('user-1'), {'bab-1'});
    });

    test('status intro tersimpan per user', () async {
      final store = GuideProgressStore();

      expect(await store.hasSeenIntro('user-1'), isFalse);

      await store.markIntroSeen('user-1');

      expect(await store.hasSeenIntro('user-1'), isTrue);
      expect(await store.hasSeenIntro('user-2'), isFalse);
    });
  });
}
