import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:rumah_quran_salima/app.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment.dart';
import 'package:rumah_quran_salima/features/assessment/presentation/widgets/assessment_list_tile.dart';
import 'package:rumah_quran_salima/core/di/repository_overrides.dart';

import 'support/fake_backend.dart';

/// E2E UI dengan backend palsu.
///
/// Jalankan agar terlihat berjalan pelan di desktop:
///   flutter test integration_test/e2e_roles_test.dart -d linux
///
/// Setiap langkah diberi jeda supaya manusia bisa mengikuti perpindahan layar
/// antar role. Data tidak menyentuh Supabase.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    RepositoryOverrides.assessment = FakeAssessmentRepository(backend);
    RepositoryOverrides.admin = FakeAdminRepository(backend);
  });

  tearDown(RepositoryOverrides.reset);

  Future<void> step(WidgetTester tester, String label) async {
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await Future<void>.delayed(const Duration(milliseconds: 750));
    await tester.pump();
    debugPrint('E2E ▸ $label');
  }

  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(
      RumahQuranSalimaApp(
        authRepository: FakeAuthRepository(backend),
        enableFirstRunGuide: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> login(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await step(tester, 'login $email');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    final scrollables = find.byType(Scrollable).hitTestable();
    if (scrollables.evaluate().isEmpty) {
      return;
    }
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: scrollables.first,
      maxScrolls: 30,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapNav(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> logout(WidgetTester tester) async {
    await tapNav(tester, 'Profil');
    await step(tester, 'membuka Profil');
    await reveal(tester, find.text('Keluar dari Akun'));
    await tester.tap(find.text('Keluar dari Akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();
    await step(tester, 'logout');
    expect(find.text('Masuk'), findsWidgets);
  }

  testWidgets('Admin: manajemen data, input penilaian, rapor, logout', (
    tester,
  ) async {
    await startApp(tester);
    await step(tester, 'layar awal');

    await login(tester, email: 'admin@test.local', password: 'admin123');
    expect(find.text('Admin Salima'), findsWidgets);

    await reveal(tester, find.text('Mulai Input'));
    await tester.tap(find.text('Mulai Input'));
    await tester.pumpAndSettle();
    await step(tester, 'memilih kategori penilaian');
    await tester.tap(find.text('Ziyadah').last);
    await tester.pumpAndSettle();
    await step(tester, 'form penilaian Ziyadah');

    expect(find.text('Penilaian Ziyadah'), findsOneWidget);

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tester.tap(find.byType(DropdownButtonFormField<String>).at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Aisyah Nur Fadhilah').last);
    await tester.pumpAndSettle();

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(1));
    await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1a').last);
    await tester.pumpAndSettle();

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(2));
    await tester.tap(find.byType(DropdownButtonFormField<String>).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1b').last);
    await tester.pumpAndSettle();

    await reveal(tester, find.byType(DropdownButtonFormField<Predicate>));
    await tester.tap(find.byType(DropdownButtonFormField<Predicate>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mumtaz').last);
    await tester.pumpAndSettle();

    await reveal(tester, find.text('Simpan Penilaian'));
    await tester.tap(find.text('Simpan Penilaian'));
    await tester.pumpAndSettle();
    await step(tester, 'menyimpan penilaian baru');
    expect(find.textContaining('berhasil disimpan'), findsWidgets);

    await tapNav(tester, 'Riwayat');
    await step(tester, 'admin membuka Riwayat');
    await tester.tap(find.byType(AssessmentListTile).first);
    await tester.pumpAndSettle();
    await step(tester, 'admin membuka detail penilaian');
    expect(find.text('Koreksi'), findsWidgets);
    expect(find.text('Hapus'), findsWidgets);

    await tester.tap(find.text('Koreksi').first);
    await tester.pumpAndSettle();
    expect(find.text('Koreksi Penilaian'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nilai numerik'),
      '90',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alasan koreksi (wajib)'),
      'Koreksi dari E2E admin.',
    );
    await tester.tap(find.text('Simpan Koreksi'));
    await tester.pumpAndSettle();
    await step(tester, 'admin mengoreksi penilaian');

    await tester.tap(find.byType(AssessmentListTile).first);
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Hapus').first);
    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'Hapus dari E2E admin.',
    );
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    await step(tester, 'admin menghapus penilaian');

    await tapNav(tester, 'Perkembangan');
    await step(tester, 'admin membuka Perkembangan');
    await reveal(tester, find.text('Perbandingan Cabang'));
    expect(find.text('Perbandingan Cabang'), findsOneWidget);
    await reveal(tester, find.text('Peringkat per Cabang'));
    expect(find.text('Peringkat per Cabang'), findsOneWidget);
    expect(find.text('Perlu Perhatian'), findsNothing);
    expect(find.text('Posisi Anda'), findsNothing);

    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Buat Rapor'));
    await tester.tap(find.text('Buat Rapor'));
    await tester.pumpAndSettle();
    await step(tester, 'admin membuka Rapor');
    expect(find.text('Unduh Rapor Individu'), findsOneWidget);
    expect(find.text('Unduh Laporan Gabungan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await reveal(tester, find.text('Manajemen Data'));
    expect(find.text('Manajemen Data'), findsWidgets);
    await tester.tap(find.text('Manajemen Data').first);
    await tester.pumpAndSettle();
    await step(tester, 'membuka Manajemen Data');

    const menus = <String, String>{
      'Cabang': 'Cabang A - Pusat',
      'Mahasantri': 'Aisyah Nur Fadhilah',
      'Pengguna & Peran': 'Ustadzah Fatimah',
      'Penugasan Musyrifah': 'Cabang A - Pusat',
      'Periode Akademik': 'Semester Ganjil 2026/2027',
      'Rubrik Penilaian': 'Ziyadah',
      'Audit Log': 'Predikat dinaikkan setelah evaluasi ulang.',
    };

    for (final entry in menus.entries) {
      await reveal(tester, find.text(entry.key));
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      await step(tester, 'admin membuka ${entry.key}');
      expect(find.textContaining(entry.value), findsWidgets);

      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    await tester.pageBack();
    await tester.pumpAndSettle();

    await logout(tester);
  });

  testWidgets('Musyrifah: dashboard cabang, riwayat, perkembangan, logout', (
    tester,
  ) async {
    await startApp(tester);
    await login(
      tester,
      email: 'musyrifah@test.local',
      password: 'musyrifah123',
    );

    expect(find.text('Ustadzah Fatimah'), findsWidgets);
    expect(find.text('Manajemen Data'), findsNothing);

    await tapNav(tester, 'Riwayat');
    await step(tester, 'musyrifah membuka Riwayat');
    expect(find.textContaining('Aisyah Nur Fadhilah'), findsWidgets);

    await tester.tap(find.byType(AssessmentListTile).first);
    await tester.pumpAndSettle();
    await step(tester, 'musyrifah membuka detail penilaian');
    expect(find.text('Koreksi'), findsWidgets);
    expect(find.text('Hapus'), findsNothing);
    await tester.tapAt(const Offset(20, 80));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Perkembangan');
    await step(tester, 'musyrifah membuka Perkembangan');
    expect(find.text('Perkembangan'), findsWidgets);
    await reveal(tester, find.text('Perlu Perhatian'));
    expect(find.text('Perlu Perhatian'), findsOneWidget);
    expect(find.text('Posisi Anda'), findsNothing);

    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Buat Rapor'));
    await tester.tap(find.text('Buat Rapor'));
    await tester.pumpAndSettle();
    await step(tester, 'membuka layar Rapor');
    expect(find.text('Unduh Rapor Individu'), findsOneWidget);
    expect(find.text('Unduh Laporan Gabungan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await logout(tester);
  });

  testWidgets('Mahasantri: ringkasan pribadi, rapor, profil, logout', (
    tester,
  ) async {
    await startApp(tester);
    await login(tester, email: 'santri@test.local', password: 'santri123');

    expect(find.text('Aisyah Nur Fadhilah'), findsWidgets);
    expect(find.text('Manajemen Data'), findsNothing);

    await reveal(tester, find.text('Rapor PDF'));
    await tester.tap(find.text('Rapor PDF'));
    await tester.pumpAndSettle();
    await step(tester, 'mahasantri membuka Rapor PDF');
    expect(find.textContaining('Rapor'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapNav(tester, 'Riwayat');
    await step(tester, 'mahasantri membuka Riwayat');
    expect(find.textContaining('Aisyah Nur Fadhilah'), findsWidgets);

    await tapNav(tester, 'Perkembangan');
    await step(tester, 'mahasantri membuka Perkembangan');
    await reveal(tester, find.text('Posisi Anda'));
    expect(find.text('Posisi Anda'), findsOneWidget);
    expect(find.text('Perlu Perhatian'), findsNothing);
    expect(find.text('Perbandingan Cabang'), findsNothing);

    await tapNav(tester, 'Profil');
    await step(tester, 'mahasantri membuka Profil');
    expect(find.textContaining('santri@test.local'), findsWidgets);

    await tester.tap(find.byTooltip('Ubah profil'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Aisyah Nur Fadhilah Putri',
    );
    await tester.tap(find.text('Simpan').last);
    await tester.pumpAndSettle();
    await step(tester, 'mahasantri mengubah profil');
    expect(find.textContaining('berhasil diperbarui'), findsWidgets);

    await logout(tester);
  });
}
