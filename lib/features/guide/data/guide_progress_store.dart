import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan progres panduan per user di perangkat.
///
/// Data ini bukan sumber data utama aplikasi; hanya status UI lokal.
class GuideProgressStore {
  static const String _completedPrefix = 'guide.completed.v1.';
  static const String _introPrefix = 'guide.intro.v1.';

  Future<Set<String>> loadCompleted(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList('$_completedPrefix$userId');
    return values?.toSet() ?? <String>{};
  }

  Future<void> saveCompleted(String userId, Set<String> chapterIds) async {
    final preferences = await SharedPreferences.getInstance();
    final sorted = chapterIds.toList()..sort();
    await preferences.setStringList('$_completedPrefix$userId', sorted);
  }

  Future<bool> hasSeenIntro(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool('$_introPrefix$userId') ?? false;
  }

  Future<void> markIntroSeen(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('$_introPrefix$userId', true);
  }
}
