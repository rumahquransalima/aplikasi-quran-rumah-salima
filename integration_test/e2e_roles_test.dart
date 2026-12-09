import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:rumah_quran_salima/app.dart';
import 'package:rumah_quran_salima/core/theme/app_colors.dart';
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

  // Jeda sengaja dibuat panjang dan bertahap agar alur mudah ditonton.
  const stepPause = Duration(milliseconds: 1600);
  const settlePause = Duration(milliseconds: 260);
  const typingDelay = Duration(milliseconds: 55);
  const scrollStep = Duration(milliseconds: 140);

  Future<void> pause(
    WidgetTester tester, [
    Duration duration = settlePause,
  ]) async {
    await Future<void>.delayed(duration);
    await tester.pump();
  }

  Future<void> settle(
    WidgetTester tester, [
    Duration extra = settlePause,
  ]) async {
    await tester.pumpAndSettle();
    await pause(tester, extra);
  }

  // Kursor buatan agar setiap gerakan dan klik terlihat oleh penonton.
  OverlayEntry? cursorEntry;
  var cursorPosition = const Offset(240, 320);
  var cursorRipple = 0.0;

  Future<void> ensureCursor(WidgetTester tester) async {
    if (cursorEntry != null && cursorEntry!.mounted) {
      return;
    }
    final overlay = tester.state<OverlayState>(find.byType(Overlay).first);
    final entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: Stack(
            children: [
              if (cursorRipple > 0)
                Positioned(
                  left: cursorPosition.dx - cursorRipple / 2,
                  top: cursorPosition.dy - cursorRipple / 2,
                  child: Container(
                    width: cursorRipple,
                    height: cursorRipple,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.emerald.withValues(alpha: 0.16),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.55),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: cursorPosition.dx - 1,
                top: cursorPosition.dy - 1,
                child: const CustomPaint(
                  size: Size(26, 30),
                  painter: _CursorPainter(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    overlay.insert(entry);
    cursorEntry = entry;
    await tester.pump();
  }

  Future<void> moveCursor(WidgetTester tester, Offset target) async {
    await ensureCursor(tester);
    final start = cursorPosition;
    const frames = 18;
    for (var frame = 1; frame <= frames; frame++) {
      final progress = Curves.easeInOutCubic.transform(frame / frames);
      cursorPosition = Offset.lerp(start, target, progress)!;
      cursorEntry!.markNeedsBuild();
      await Future<void>.delayed(const Duration(milliseconds: 22));
      await tester.pump();
    }
  }

  Future<void> pulseCursor(WidgetTester tester) async {
    for (final size in const [10.0, 16.0, 22.0, 28.0]) {
      cursorRipple = size;
      cursorEntry!.markNeedsBuild();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await tester.pump();
    }
  }

  Future<void> fadeCursorRipple(WidgetTester tester) async {
    for (final size in const [22.0, 14.0, 0.0]) {
      cursorRipple = size;
      cursorEntry!.markNeedsBuild();
      await Future<void>.delayed(const Duration(milliseconds: 55));
      await tester.pump();
    }
  }

  Future<void> tapWithCursor(WidgetTester tester, Finder finder) async {
    final target = tester.getCenter(finder);
    await moveCursor(tester, target);
    await pulseCursor(tester);
    await tester.tap(finder);
    await fadeCursorRipple(tester);
  }

  Future<void> tapPointWithCursor(WidgetTester tester, Offset point) async {
    await moveCursor(tester, point);
    await pulseCursor(tester);
    await tester.tapAt(point);
    await fadeCursorRipple(tester);
  }

  Future<void> tapBack(WidgetTester tester) async {
    final viaType = find.byType(BackButton);
    final viaTooltip = find.byTooltip('Back');
    final target = viaType.evaluate().isNotEmpty
        ? viaType.first
        : viaTooltip.evaluate().isNotEmpty
        ? viaTooltip.first
        : null;
    if (target != null) {
      await tapWithCursor(tester, target);
      return;
    }
    await moveCursor(tester, const Offset(28, 48));
    await pulseCursor(tester);
    await tester.pageBack();
    await fadeCursorRipple(tester);
  }

  Future<OverlayEntry> showCaption(WidgetTester tester, String label) async {
    final overlay = tester.state<OverlayState>(find.byType(Overlay).first);
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        top: 12,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.gold),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'E2E ▸ $label',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.paper,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (cursorEntry != null && cursorEntry!.mounted) {
      overlay.insert(entry, below: cursorEntry);
    } else {
      overlay.insert(entry);
    }
    await tester.pump();
    return entry;
  }

  Future<void> step(WidgetTester tester, String label) async {
    debugPrint('E2E ▸ $label');
    final caption = await showCaption(tester, label);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await pause(tester, stepPause);
    caption.remove();
    await settle(tester);
  }

  Future<void> typeInto(WidgetTester tester, Finder finder, String text) async {
    await tester.showKeyboard(finder);
    for (var index = 1; index <= text.length; index++) {
      await tester.enterText(finder, text.substring(0, index));
      await tester.pump(typingDelay);
    }
    await settle(tester);
  }

  Future<void> startApp(WidgetTester tester) async {
    cursorEntry = null;
    cursorPosition = const Offset(240, 320);
    cursorRipple = 0;
    await tester.pumpWidget(
      RumahQuranSalimaApp(
        authRepository: FakeAuthRepository(backend),
        enableFirstRunGuide: false,
      ),
    );
    await settle(tester);
    await ensureCursor(tester);
  }

  Future<void> login(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    await tapWithCursor(tester, find.text('Masuk'));
    await settle(tester);
    await typeInto(tester, find.byType(TextFormField).at(0), email);
    await typeInto(tester, find.byType(TextFormField).at(1), password);
    await tapWithCursor(tester, find.text('Masuk'));
    await settle(tester);
    await step(tester, 'login $email');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    final scrollables = find.byType(Scrollable).hitTestable();
    if (scrollables.evaluate().isEmpty) {
      return;
    }
    await tester.scrollUntilVisible(
      finder,
      140,
      scrollable: scrollables.first,
      maxScrolls: 40,
      duration: scrollStep,
    );
    await settle(tester, const Duration(milliseconds: 500));
  }

  Future<void> tapNav(WidgetTester tester, String label) async {
    await tapWithCursor(tester, find.text(label).last);
    await settle(tester);
  }

  Future<void> logout(WidgetTester tester) async {
    await tapNav(tester, 'Profil');
    await step(tester, 'membuka Profil');
    await reveal(tester, find.text('Keluar dari Akun'));
    await tapWithCursor(tester, find.text('Keluar dari Akun'));
    await settle(tester);
    await tapWithCursor(tester, find.text('Keluar').last);
    await settle(tester);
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
    await tapWithCursor(tester, find.text('Mulai Input'));
    await settle(tester);
    await step(tester, 'memilih kategori penilaian');
    await tapWithCursor(tester, find.text('Ziyadah').last);
    await settle(tester);
    await step(tester, 'form penilaian Ziyadah');

    expect(find.text('Penilaian Ziyadah'), findsOneWidget);

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await settle(tester);
    await tapWithCursor(
      tester,
      find.textContaining('Aisyah Nur Fadhilah').last,
    );
    await settle(tester);

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(1));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('1a').last);
    await settle(tester);

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(2));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(2),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('1b').last);
    await settle(tester);

    await reveal(tester, find.byType(DropdownButtonFormField<Predicate>));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<Predicate>),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Mumtaz').last);
    await settle(tester);

    await reveal(tester, find.text('Simpan Penilaian'));
    await tapWithCursor(tester, find.text('Simpan Penilaian'));
    await settle(tester);
    await step(tester, 'menyimpan penilaian baru');
    expect(find.textContaining('berhasil disimpan'), findsWidgets);

    await tapNav(tester, 'Riwayat');
    await step(tester, 'admin membuka Riwayat');
    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await step(tester, 'admin membuka detail penilaian');
    expect(find.text('Koreksi'), findsWidgets);
    expect(find.text('Hapus'), findsWidgets);

    await tapWithCursor(tester, find.text('Koreksi').first);
    await settle(tester);
    expect(find.text('Koreksi Penilaian'), findsOneWidget);
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nilai numerik'),
      '90',
    );
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Alasan koreksi (wajib)'),
      'Koreksi dari E2E admin.',
    );
    await tapWithCursor(tester, find.text('Simpan Koreksi'));
    await settle(tester);
    await step(tester, 'admin mengoreksi penilaian');

    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await reveal(tester, find.text('Hapus').first);
    await tapWithCursor(tester, find.text('Hapus').first);
    await settle(tester);
    await typeInto(
      tester,
      find.byType(TextField).last,
      'Hapus dari E2E admin.',
    );
    await tapWithCursor(tester, find.text('Hapus').last);
    await settle(tester);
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
    await tapWithCursor(tester, find.text('Buat Rapor'));
    await settle(tester);
    await step(tester, 'admin membuka Rapor');
    expect(find.text('Unduh Rapor Individu'), findsOneWidget);
    expect(find.text('Unduh Laporan Gabungan'), findsOneWidget);
    await tapBack(tester);
    await settle(tester);

    await reveal(tester, find.text('Manajemen Data'));
    expect(find.text('Manajemen Data'), findsWidgets);
    await tapWithCursor(tester, find.text('Manajemen Data').first);
    await settle(tester);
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
      await tapWithCursor(tester, find.text(entry.key));
      await settle(tester);
      await step(tester, 'admin membuka ${entry.key}');
      expect(find.textContaining(entry.value), findsWidgets);

      await tapBack(tester);
      await settle(tester);
    }

    await tapBack(tester);
    await settle(tester);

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

    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await step(tester, 'musyrifah membuka detail penilaian');
    expect(find.text('Koreksi'), findsWidgets);
    expect(find.text('Hapus'), findsNothing);
    await tapPointWithCursor(tester, const Offset(20, 80));
    await settle(tester);

    await tapNav(tester, 'Perkembangan');
    await step(tester, 'musyrifah membuka Perkembangan');
    expect(find.text('Perkembangan'), findsWidgets);
    await reveal(tester, find.text('Perlu Perhatian'));
    expect(find.text('Perlu Perhatian'), findsOneWidget);
    expect(find.text('Posisi Anda'), findsNothing);

    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Buat Rapor'));
    await tapWithCursor(tester, find.text('Buat Rapor'));
    await settle(tester);
    await step(tester, 'membuka layar Rapor');
    expect(find.text('Unduh Rapor Individu'), findsOneWidget);
    expect(find.text('Unduh Laporan Gabungan'), findsOneWidget);
    await tapBack(tester);
    await settle(tester);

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
    await tapWithCursor(tester, find.text('Rapor PDF'));
    await settle(tester);
    await step(tester, 'mahasantri membuka Rapor PDF');
    expect(find.textContaining('Rapor'), findsWidgets);
    await tapBack(tester);
    await settle(tester);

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

    await tapWithCursor(tester, find.byTooltip('Ubah profil'));
    await settle(tester);
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Aisyah Nur Fadhilah Putri',
    );
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'mahasantri mengubah profil');
    expect(find.textContaining('berhasil diperbarui'), findsWidgets);

    await logout(tester);
  });
}

/// Panah kursor bergaya pointer dengan garis luar, agar jelas terlihat di
/// atas konten aplikasi.
class _CursorPainter extends CustomPainter {
  const _CursorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(1, 1)
      ..lineTo(1, 23)
      ..lineTo(6.5, 18)
      ..lineTo(10.5, 27)
      ..lineTo(14.5, 25)
      ..lineTo(10.6, 16)
      ..lineTo(18.5, 16)
      ..close();

    canvas.drawPath(
      path.shift(const Offset(1.4, 1.8)),
      Paint()..color = AppColors.ink.withValues(alpha: 0.22),
    );
    canvas.drawPath(path, Paint()..color = AppColors.paper);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CursorPainter oldDelegate) => false;
}
