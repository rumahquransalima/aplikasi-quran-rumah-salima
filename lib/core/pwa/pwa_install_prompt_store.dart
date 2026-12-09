import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan status saran pemasangan PWA di perangkat.
///
/// Saran tidak boleh muncul terus-menerus: setelah ditutup ia disnooze, dan
/// setelah aplikasi terpasang ia tidak ditampilkan lagi.
class PwaInstallPromptStore {
  static const String _snoozeKey = 'pwa.install.snooze.v1';
  static const String _installedKey = 'pwa.install.done.v1';

  static const Duration defaultSnooze = Duration(days: 7);

  Future<bool> shouldPrompt({DateTime? now}) async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(_installedKey) ?? false) {
      return false;
    }

    final snoozedUntil = preferences.getInt(_snoozeKey);
    if (snoozedUntil == null) {
      return true;
    }

    final current = now ?? DateTime.now();
    return current.millisecondsSinceEpoch >= snoozedUntil;
  }

  Future<void> snooze({
    DateTime? now,
    Duration duration = defaultSnooze,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final until = (now ?? DateTime.now()).add(duration);
    await preferences.setInt(_snoozeKey, until.millisecondsSinceEpoch);
  }

  Future<void> markInstalled() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_installedKey, true);
    await preferences.remove(_snoozeKey);
  }
}
