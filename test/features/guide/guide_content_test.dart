import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/features/auth/domain/user_role.dart';
import 'package:rumah_quran_salima/features/guide/domain/guide_content.dart';
import 'package:rumah_quran_salima/features/guide/domain/guide_models.dart';

void main() {
  group('GuideContent', () {
    test('menyediakan jumlah bab sesuai role', () {
      expect(GuideContent.forRole(UserRole.admin), hasLength(14));
      expect(GuideContent.forRole(UserRole.musyrifah), hasLength(9));
      expect(GuideContent.forRole(UserRole.mahasantri), hasLength(7));
    });

    for (final role in UserRole.values) {
      test('konten ${role.value} lengkap dan id unik', () {
        final chapters = GuideContent.forRole(role);

        expect(chapters, isNotEmpty);
        expect(
          chapters.map((chapter) => chapter.id).toSet(),
          hasLength(chapters.length),
          reason: 'Setiap id bab harus unik.',
        );

        for (final chapter in chapters) {
          expect(chapter.id.trim(), isNotEmpty);
          expect(chapter.title.trim(), isNotEmpty);
          expect(chapter.goal.trim(), isNotEmpty);
          expect(chapter.steps, isNotEmpty);
          for (final step in chapter.steps) {
            expect(step.trim(), isNotEmpty);
          }
          expect(
            chapter.target,
            isNotNull,
            reason: 'Bab ${chapter.id} sebaiknya punya tombol coba.',
          );
        }
      });
    }

    test('urutan bab admin dimulai dari pengenalan dashboard', () {
      const expectedTargets = [
        GuideTarget.homeTab,
        GuideTarget.adminBranches,
        GuideTarget.adminStudents,
      ];

      expect(
        GuideContent.admin.take(3).map((chapter) => chapter.target),
        expectedTargets,
      );
    });

    test('bab tautkan akun mengikuti alur layar Mahasantri', () {
      final chapter = GuideContent.admin.firstWhere(
        (chapter) => chapter.id == 'admin-tautkan-akun',
      );
      final steps = chapter.steps.join(' ');

      expect(steps, contains('Akun mahasantri (opsional)'));
      expect(steps, isNot(contains('Tautkan Akun')));
    });
  });
}
