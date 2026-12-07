import '../../auth/domain/user_role.dart';
import 'guide_content_admin.dart';
import 'guide_content_mahasantri.dart';
import 'guide_content_musyrifah.dart';
import 'guide_models.dart';

/// Sumber konten panduan in-app per role.
abstract final class GuideContent {
  static List<GuideChapter> forRole(UserRole role) {
    return switch (role) {
      UserRole.admin => adminGuideChapters,
      UserRole.musyrifah => musyrifahGuideChapters,
      UserRole.mahasantri => mahasantriGuideChapters,
    };
  }

  static List<GuideChapter> get admin => adminGuideChapters;
  static List<GuideChapter> get musyrifah => musyrifahGuideChapters;
  static List<GuideChapter> get mahasantri => mahasantriGuideChapters;
}
