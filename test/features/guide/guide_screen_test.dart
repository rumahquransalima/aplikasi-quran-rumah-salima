import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/auth/domain/app_user.dart';
import 'package:rumah_quran_salima/features/auth/domain/user_role.dart';
import 'package:rumah_quran_salima/features/guide/data/guide_progress_store.dart';
import 'package:rumah_quran_salima/features/guide/domain/guide_content.dart';
import 'package:rumah_quran_salima/features/guide/presentation/guide_chapter_screen.dart';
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

  testWidgets('Coba sekarang pada bab tab memanggil onOpenTab', (tester) async {
    var openedTab = -1;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: GuideChapterScreen(
          user: _user(),
          chapter: GuideContent.admin.first,
          onOpenTab: (index) => openedTab = index,
          progressStore: GuideProgressStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Coba sekarang'), 300);
    await tester.tap(find.text('Coba sekarang'));
    await tester.pumpAndSettle();

    expect(openedTab, 0);
  });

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

AppUser _user() {
  return const AppUser(
    id: 'user-1',
    fullName: 'Aisyah',
    email: 'aisyah@test.local',
    role: UserRole.admin,
    isActive: true,
  );
}
