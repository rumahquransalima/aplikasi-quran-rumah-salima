import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/pwa/pwa_install_prompt_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('menampilkan saran saat belum pernah ditutup', () async {
    final store = PwaInstallPromptStore();
    expect(await store.shouldPrompt(), isTrue);
  });

  test('snooze menahan saran sampai waktunya habis', () async {
    final store = PwaInstallPromptStore();
    final now = DateTime(2026, 12, 9, 10);

    await store.snooze(now: now);

    expect(
      await store.shouldPrompt(now: now.add(const Duration(days: 6))),
      isFalse,
    );
    expect(
      await store.shouldPrompt(now: now.add(const Duration(days: 7))),
      isTrue,
    );
  });

  test('saran tidak muncul lagi setelah aplikasi terpasang', () async {
    final store = PwaInstallPromptStore();
    final now = DateTime(2026, 12, 9, 10);

    await store.snooze(now: now, duration: const Duration(days: 1));
    await store.markInstalled();

    expect(
      await store.shouldPrompt(now: now.add(const Duration(days: 30))),
      isFalse,
    );
  });
}
