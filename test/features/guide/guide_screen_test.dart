import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/auth/domain/app_user.dart';
import 'package:rumah_quran_salima/features/auth/domain/user_role.dart';
import 'package:rumah_quran_salima/features/guide/data/guide_progress_store.dart';
import 'package:rumah_quran_salima/features/guide/domain/guide_content.dart';
import 'package:rumah_quran_salima/features/guide/domain/guide_models.dart';
import 'package:rumah_quran_salima/features/guide/presentation/guide_intro_screen.dart';
import 'package:rumah_quran_salima/features/guide/presentation/guide_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('menandai bab selesai menambah progres', (tester) async {
    final store = GuideProgressStore();
    final user = _user();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: GuideScreen(user: user, onOpenTab: (_) {}, progressStore: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 dari 14 bab selesai'), findsOneWidget);

    await tester.tap(find.text('Lanjutkan Bab 1'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk & Mengenal Dashboard'), findsOneWidget);

    await tester.tap(find.text('Tandai Selesai'));
    await tester.pumpAndSettle();

    expect(find.text('1 dari 14 bab selesai'), findsOneWidget);
    expect(await store.loadCompleted(user.id), contains('admin-masuk'));
  });

  final admin = _user();
  final mahasantri = _user(
    id: 'user-2',
    fullName: 'Maryam',
    role: UserRole.mahasantri,
  );
  final tabCases = <({AppUser user, GuideChapter chapter, int index})>[
    (user: admin, chapter: GuideContent.admin.first, index: 0),
    (
      user: admin,
      chapter: GuideContent.admin.firstWhere(
        (chapter) => chapter.target == GuideTarget.progressTab,
      ),
      index: 1,
    ),
    (
      user: admin,
      chapter: GuideContent.admin.firstWhere(
        (chapter) => chapter.target == GuideTarget.historyTab,
      ),
      index: 2,
    ),
    (
      user: mahasantri,
      chapter: GuideContent.mahasantri.firstWhere(
        (chapter) => chapter.target == GuideTarget.profileTab,
      ),
      index: 3,
    ),
  ];

  for (final tabCase in tabCases) {
    testWidgets(
      'Coba sekarang menutup panduan dan membuka tab ${tabCase.index}',
      (tester) async {
        var openedTab = -1;
        final store = GuideProgressStore();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GuideScreen(
                            user: tabCase.user,
                            onOpenTab: (index) => openedTab = index,
                            progressStore: store,
                          ),
                        ),
                      ),
                      child: const Text('ROOT'),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('ROOT'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text(tabCase.chapter.title), 300);
        await tester.tap(find.text(tabCase.chapter.title));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Coba sekarang'), 300);
        await tester.tap(find.text('Coba sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('ROOT'), findsOneWidget);
        expect(find.text('Panduan ${tabCase.user.role.label}'), findsNothing);
        expect(find.text('Coba sekarang'), findsNothing);
        expect(openedTab, tabCase.index);
      },
    );
  }

  testWidgets('intro menandai sudah dilihat lalu membuka daftar bab', (
    tester,
  ) async {
    final store = GuideProgressStore();
    final user = _user();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: GuideIntroScreen(
          user: user,
          onOpenTab: (_) {},
          progressStore: store,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(await store.hasSeenIntro(user.id), isFalse);

    await tester.tap(find.text('Mulai dari Bab 1'));
    await tester.pumpAndSettle();

    expect(await store.hasSeenIntro(user.id), isTrue);
    expect(find.text('Panduan Admin'), findsOneWidget);
    expect(find.text('Daftar Bab'), findsOneWidget);
  });

  testWidgets('lewati menutup intro dan menandainya sudah dilihat', (
    tester,
  ) async {
    final store = GuideProgressStore();
    final user = _user();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GuideIntroScreen(
                      user: user,
                      onOpenTab: (_) {},
                      progressStore: store,
                    ),
                  ),
                ),
                child: const Text('Buka panduan'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Buka panduan'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang, Aisyah'), findsOneWidget);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.text('Buka panduan'), findsOneWidget);
    expect(await store.hasSeenIntro(user.id), isTrue);
  });
}

AppUser _user({
  String id = 'user-1',
  String fullName = 'Aisyah',
  UserRole role = UserRole.admin,
}) {
  return AppUser(
    id: id,
    fullName: fullName,
    email: 'aisyah@test.local',
    role: role,
    isActive: true,
  );
}
