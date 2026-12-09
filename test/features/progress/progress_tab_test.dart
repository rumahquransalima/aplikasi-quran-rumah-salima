import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/auth/domain/app_user.dart';
import 'package:rumah_quran_salima/features/auth/domain/user_role.dart';
import 'package:rumah_quran_salima/features/progress/presentation/widgets/progress_filter_bar.dart';

import '../../../integration_test/support/fake_backend.dart';
import 'support/progress_test_harness.dart';

void main() {
  testWidgets('Admin melihat filter cabang dan subtitle lintas cabang', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-admin');

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan perkembangan seluruh cabang.'), findsOneWidget);
    expect(find.textContaining('Cabang: Semua cabang'), findsOneWidget);
  });

  testWidgets('Mahasantri tanpa profil students melihat pesan penautan', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    const user = AppUser(
      id: 'u-x',
      fullName: 'Santri Baru',
      role: UserRole.mahasantri,
      isActive: true,
    );

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(FakeBackend())),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Akun Anda belum terhubung ke data mahasantri'),
      findsOneWidget,
    );
    expect(find.text('Posisi Anda'), findsNothing);
  });

  testWidgets('Musyrifah satu cabang tidak melihat filter cabang', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-musyrifah');
    final singleBranchUser = AppUser(
      id: user.id,
      fullName: user.fullName,
      role: user.role,
      isActive: true,
      branches: [user.branches.first],
    );

    await tester.pumpWidget(
      progressApp(singleBranchUser, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Cabang:'), findsNothing);
  });

  testWidgets('Admin melihat perbandingan cabang dan peringkat per cabang', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-admin');

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Perbandingan Cabang'), findsOneWidget);
    expect(find.text('Peringkat per Cabang'), findsOneWidget);
    expect(find.text('Perlu Perhatian'), findsNothing);
    expect(find.text('Posisi Anda'), findsNothing);
  });

  testWidgets('Musyrifah melihat perlu perhatian dan tidak melihat posisi', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-musyrifah');

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Perlu Perhatian'), findsOneWidget);
    expect(find.text('Posisi Anda'), findsNothing);
  });

  testWidgets('Mahasantri melihat posisi pribadi tanpa data supervisor', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-santri');

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Posisi Anda'), findsOneWidget);
    expect(find.text('Perlu Perhatian'), findsNothing);
    expect(find.text('Perbandingan Cabang'), findsNothing);
    expect(find.textContaining('dari 2 mahasantri'), findsOneWidget);
  });

  testWidgets('filter kategori menyaring peringkat dan perbandingan periode', (
    tester,
  ) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-admin');

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Kategori:'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tahsin').last);
    await tester.pumpAndSettle();

    expect(find.text('Muhammad Fathan'), findsNothing);
    expect(find.text('Aisyah Nur Fadhilah'), findsWidgets);
  });

  testWidgets('memilih semua periode menampilkan tombol reset', (tester) async {
    useLargeProgressViewport(tester);
    final backend = FakeBackend();
    final user = await signedInUser(backend, 'u-admin');

    await tester.pumpWidget(
      progressApp(user, FakeAssessmentRepository(backend)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reset'), findsNothing);

    await tester.tap(find.textContaining('Periode:'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua periode').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Periode: Semua periode'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
  });

  testWidgets('banner truncation menyebut batas data', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: ProgressTruncationBanner()),
      ),
    );

    expect(find.textContaining('20.000 penilaian terbaru'), findsOneWidget);
  });
}
