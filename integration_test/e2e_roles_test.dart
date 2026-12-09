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
/// Setiap bab fitur diberi banner besar, lalu setiap langkah diberi caption
/// kecil. Data tidak menyentuh Supabase.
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
  const chapterPause = Duration(milliseconds: 3000);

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

  /// Banner pembuka bab: judul besar, tampil lebih lama, mudah dibaca.
  Future<void> chapter(WidgetTester tester, int number, String title) async {
    debugPrint('E2E ▶ BAB $number — $title');
    final overlay = tester.state<OverlayState>(find.byType(Overlay).first);
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        top: 16,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 640),
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              decoration: BoxDecoration(
                color: AppColors.emeraldDeep.withValues(alpha: 0.97),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.gold, width: 1.6),
                boxShadow: AppColors.liftedShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'BAB $number',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.cream,
                      fontSize: 27,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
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
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await pause(tester, chapterPause);
    entry.remove();
    await settle(tester);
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

  /// Membawa [finder] ke layar walau target berada di atas posisi gulir saat
  /// ini (mis. kembali dari form ke beranda). Bisa menggulir ke bawah lalu ke
  /// atas sampai target terbangun.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      final scrollables = find.byType(Scrollable).hitTestable();
      if (scrollables.evaluate().isEmpty) {
        return;
      }
      final scrollable = scrollables.first;
      for (final delta in const [-140.0, 140.0]) {
        for (var attempt = 0; attempt < 32; attempt++) {
          if (finder.evaluate().isNotEmpty) {
            break;
          }
          await tester.drag(scrollable, Offset(0, delta));
          await tester.pump(scrollStep);
        }
        if (finder.evaluate().isNotEmpty) {
          break;
        }
      }
    }
    if (finder.evaluate().isEmpty) {
      return;
    }
    await tester.ensureVisible(finder.first);
    await settle(tester, const Duration(milliseconds: 450));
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

  Future<void> tapNav(WidgetTester tester, String label) async {
    await tapWithCursor(tester, find.text(label).last);
    await settle(tester);
  }

  Future<void> closeSheet(WidgetTester tester) async {
    await tapPointWithCursor(tester, const Offset(20, 90));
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

  // ---------------------------------------------------------------------------
  // Helper alur penilaian.
  // ---------------------------------------------------------------------------

  Future<void> openAssessmentForm(WidgetTester tester, String category) async {
    await reveal(tester, find.text('Mulai Input'));
    await tapWithCursor(tester, find.text('Mulai Input'));
    await settle(tester);
    await step(tester, 'membuka daftar kategori penilaian');
    await tapWithCursor(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(category),
      ),
    );
    await settle(tester);
    await step(tester, 'form penilaian $category');
  }

  Future<void> fillAssessment(
    WidgetTester tester, {
    required String student,
    String juzStart = '1a',
    String juzEnd = '1b',
    String predicate = 'Mumtaz',
    String? score,
    String? notes,
  }) async {
    final juzDropdowns = find.byType(DropdownButtonFormField<String>);
    await reveal(tester, juzDropdowns.at(0));
    await tapWithCursor(tester, juzDropdowns.at(0));
    await settle(tester);
    await tapWithCursor(tester, find.textContaining(student).last);
    await settle(tester);
    await step(tester, 'memilih mahasantri');

    await reveal(tester, juzDropdowns.at(1));
    await tapWithCursor(tester, juzDropdowns.at(1));
    await settle(tester);
    await tapWithCursor(tester, find.text(juzStart).last);
    await settle(tester);
    await tapWithCursor(tester, juzDropdowns.at(2));
    await settle(tester);
    await tapWithCursor(tester, find.text(juzEnd).last);
    await settle(tester);
    await step(tester, 'memilih rentang juz');

    await reveal(tester, find.byType(DropdownButtonFormField<Predicate>));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<Predicate>),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text(predicate).last);
    await settle(tester);
    await step(tester, 'memilih predikat $predicate');

    if (score != null) {
      await typeInto(tester, find.byType(TextFormField).at(0), score);
    }
    if (notes != null) {
      await typeInto(tester, find.byType(TextFormField).at(1), notes);
    }
  }

  Future<void> submitAssessment(WidgetTester tester, String category) async {
    await reveal(tester, find.text('Simpan Penilaian'));
    await tapWithCursor(tester, find.text('Simpan Penilaian'));
    await settle(tester);
    await step(tester, 'menyimpan penilaian $category');
    expect(find.textContaining('berhasil disimpan'), findsWidgets);
  }

  Future<void> pickProgressFilter(
    WidgetTester tester,
    String chipPrefix,
    String option,
  ) async {
    final chip = find.textContaining(chipPrefix);
    await reveal(tester, chip);
    await tapWithCursor(tester, chip.first);
    await settle(tester);
    await step(tester, 'membuka filter $chipPrefix');
    await tapWithCursor(tester, find.text(option).last);
    await settle(tester);
    await step(tester, 'memilih $option');
  }

  Future<void> openAdminSection(WidgetTester tester, String title) async {
    await reveal(tester, find.text(title));
    await tapWithCursor(tester, find.text(title).first);
    await settle(tester);
    await step(tester, 'membuka menu $title');
  }

  Future<void> openGuideChapter(
    WidgetTester tester,
    String chapterTitle,
  ) async {
    await reveal(tester, find.text('Panduan Penggunaan'));
    await tapWithCursor(tester, find.text('Panduan Penggunaan'));
    await settle(tester);
    await step(tester, 'membuka daftar bab panduan');
    await tapWithCursor(tester, find.text(chapterTitle));
    await settle(tester);
    await step(tester, 'membuka bab: $chapterTitle');
    expect(find.textContaining('BAB'), findsWidgets);
    final markDone = find.text('Tandai Selesai');
    if (markDone.evaluate().isNotEmpty) {
      await tapWithCursor(tester, markDone);
      await settle(tester);
      await step(tester, 'menandai bab selesai');
      expect(find.text('Daftar Bab'), findsOneWidget);
    } else {
      await step(tester, 'bab sudah selesai');
      await tapBack(tester);
      await settle(tester);
      expect(find.text('Daftar Bab'), findsOneWidget);
    }
    await tapBack(tester);
    await settle(tester);
  }

  // ---------------------------------------------------------------------------
  // ADMIN — 8 bab tutorial.
  // ---------------------------------------------------------------------------
  testWidgets('Admin: tutorial lengkap manajemen, penilaian, rapor', (
    tester,
  ) async {
    await startApp(tester);

    await chapter(tester, 1, 'Masuk & Beranda Admin');
    await step(tester, 'layar awal aplikasi');
    await login(tester, email: 'admin@test.local', password: 'admin123');
    expect(find.text('Admin Salima'), findsWidgets);
    expect(find.text('Semua cabang'), findsWidgets);
    await step(tester, 'dashboard admin lintas cabang');
    await reveal(tester, find.text('Statistik'));
    expect(find.text('Statistik'), findsOneWidget);
    await reveal(tester, find.text('Akses Cepat'));
    expect(find.text('Manajemen Data'), findsWidgets);

    await chapter(tester, 2, 'Input Enam Kategori Penilaian');
    await openAssessmentForm(tester, 'Ziyadah');
    expect(find.text('Penilaian Ziyadah'), findsOneWidget);

    // Tunjukkan validasi form sebelum diisi.
    await reveal(tester, find.text('Simpan Penilaian'));
    await tapWithCursor(tester, find.text('Simpan Penilaian'));
    await settle(tester);
    expect(find.text('Mahasantri wajib dipilih.'), findsOneWidget);
    await step(tester, 'validasi wajib diisi berjalan');

    await fillAssessment(
      tester,
      student: 'Aisyah Nur Fadhilah',
      predicate: 'Mumtaz',
      score: '95',
      notes: 'Setoran ziyadah dari tutorial E2E.',
    );
    await submitAssessment(tester, 'Ziyadah');

    const categories = <String>[
      'Murojaah',
      'Tahsin',
      'Tashih',
      "Tasmi'",
      'Juziah',
    ];
    for (final category in categories) {
      await openAssessmentForm(tester, category);
      await fillAssessment(
        tester,
        student: 'Muhammad Fathan',
        predicate: 'Jayyid Jiddan',
        score: '84',
        notes: 'Catatan $category dari tutorial E2E.',
      );
      await submitAssessment(tester, category);
    }

    await chapter(tester, 3, 'Riwayat, Pencarian & Filter');
    await tapNav(tester, 'Riwayat');
    await step(tester, 'membuka riwayat penilaian');
    expect(find.text('Riwayat Penilaian'), findsOneWidget);

    await typeInto(tester, find.byType(TextField).first, 'Khadijah');
    await settle(tester, const Duration(milliseconds: 600));
    expect(find.textContaining('Khadijah Az-Zahra'), findsWidgets);
    await step(tester, 'mencari nama mahasantri');
    await tapWithCursor(tester, find.byTooltip('Hapus pencarian'));
    await settle(tester);

    await reveal(tester, find.widgetWithText(ChoiceChip, 'Ziyadah'));
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Ziyadah'));
    await settle(tester);
    await step(tester, 'filter kategori Ziyadah');
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Semua'));
    await settle(tester);

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang B - Timur').last);
    await settle(tester);
    await step(tester, 'filter cabang B');
    expect(find.textContaining('Khadijah Az-Zahra'), findsWidgets);

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(1));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Semua periode').last);
    await settle(tester);
    await step(tester, 'filter semua periode');

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await settle(tester);
    await tapWithCursor(
      tester,
      find.text('Semua cabang yang dapat diakses').last,
    );
    await settle(tester);
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Semester Ganjil 2026/2027').last);
    await settle(tester);
    await step(tester, 'mengembalikan filter');

    await chapter(tester, 4, 'Detail, Koreksi & Hapus Penilaian');
    await reveal(tester, find.byType(AssessmentListTile).first);
    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await step(tester, 'membuka detail penilaian');
    expect(find.text('Koreksi'), findsWidgets);
    expect(find.text('Hapus'), findsWidgets);

    await reveal(tester, find.text('Koreksi').first);
    await tapWithCursor(tester, find.text('Koreksi').first);
    await settle(tester);
    await step(tester, 'membuka dialog koreksi');
    expect(find.text('Koreksi Penilaian'), findsOneWidget);
    final correctionDialog = find.byType(AlertDialog);
    await typeInto(
      tester,
      find.descendant(
        of: correctionDialog,
        matching: find.widgetWithText(TextFormField, 'Nilai numerik'),
      ),
      '90',
    );
    await typeInto(
      tester,
      find.descendant(
        of: correctionDialog,
        matching: find.widgetWithText(TextFormField, 'Alasan koreksi (wajib)'),
      ),
      'Koreksi dari E2E admin.',
    );
    await tapWithCursor(tester, find.text('Simpan Koreksi'));
    await settle(tester);
    await step(tester, 'menyimpan koreksi penilaian');

    await reveal(tester, find.byType(AssessmentListTile).first);
    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await reveal(tester, find.text('Hapus').first);
    await tapWithCursor(tester, find.text('Hapus').first);
    await settle(tester);
    await step(tester, 'membuka dialog hapus');
    await typeInto(
      tester,
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .last,
      'Hapus dari E2E admin.',
    );
    await tapWithCursor(tester, find.text('Hapus').last);
    await settle(tester);
    await step(tester, 'admin menghapus penilaian');

    await chapter(tester, 5, 'Rapor Individu & Laporan Gabungan');
    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Buat Rapor'));
    await tapWithCursor(tester, find.text('Buat Rapor'));
    await settle(tester);
    await step(tester, 'membuka layar rapor');
    expect(find.text('Rapor Individu'), findsOneWidget);
    expect(find.text('Unduh Rapor Individu'), findsOneWidget);
    expect(find.text('Laporan Gabungan'), findsOneWidget);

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
    await step(tester, 'memilih mahasantri untuk rapor individu');

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(1));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang A - Pusat').last);
    await settle(tester);
    await step(tester, 'memilih cakupan laporan gabungan');
    await tapBack(tester);
    await settle(tester);

    await chapter(tester, 6, 'Perkembangan & Filter Analitik');
    await tapNav(tester, 'Perkembangan');
    await step(tester, 'membuka perkembangan admin');
    await reveal(tester, find.text('Perbandingan Cabang'));
    expect(find.text('Perbandingan Cabang'), findsOneWidget);
    await reveal(tester, find.text('Peringkat per Cabang'));
    expect(find.text('Peringkat per Cabang'), findsOneWidget);
    expect(find.text('Perlu Perhatian'), findsNothing);
    expect(find.text('Posisi Anda'), findsNothing);

    await pickProgressFilter(tester, 'Periode:', 'Semua periode');
    expect(find.text('Periode: Semua periode'), findsOneWidget);
    await pickProgressFilter(tester, 'Kategori:', 'Ziyadah');
    expect(find.text('Kategori: Ziyadah'), findsOneWidget);
    await pickProgressFilter(tester, 'Cabang:', 'Cabang B - Timur');
    expect(find.text('Cabang: Cabang B - Timur'), findsOneWidget);
    await reveal(tester, find.text('Reset'));
    await tapWithCursor(tester, find.text('Reset'));
    await settle(tester);
    await step(tester, 'mengatur ulang semua filter');
    expect(find.textContaining('Periode: Semester Ganjil'), findsWidgets);

    await chapter(tester, 7, 'Manajemen Data & Audit Log');
    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Manajemen Data'));
    await tapWithCursor(tester, find.text('Manajemen Data').first);
    await settle(tester);
    await step(tester, 'membuka pusat kendali Manajemen Data');

    // Cabang: tambah lalu ubah.
    await openAdminSection(tester, 'Cabang');
    expect(find.text('Cabang A - Pusat'), findsWidgets);
    await tapWithCursor(tester, find.byTooltip('Tambah cabang'));
    await settle(tester);
    await step(tester, 'membuka form tambah cabang');
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama cabang'),
      'Cabang D - Selatan',
    );
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'menyimpan cabang baru');
    await reveal(tester, find.text('Cabang D - Selatan'));
    expect(find.text('Cabang D - Selatan'), findsWidgets);
    await tapWithCursor(tester, find.text('Cabang D - Selatan'));
    await settle(tester);
    expect(find.text('Ubah Cabang'), findsOneWidget);
    await tapWithCursor(tester, find.text('Cabang aktif'));
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang aktif'));
    await settle(tester);
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'mengubah data cabang');
    await tapBack(tester);
    await settle(tester);

    // Mahasantri: tambah lalu buka form ubah.
    await openAdminSection(tester, 'Mahasantri');
    await tapWithCursor(tester, find.byTooltip('Tambah mahasantri'));
    await settle(tester);
    await step(tester, 'membuka form tambah mahasantri');
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Fatimah Az-Zahra',
    );
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'NIS (opsional)'),
      'A-003',
    );
    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang B - Timur').last);
    await settle(tester);
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'menyimpan mahasantri baru');
    await reveal(tester, find.text('Fatimah Az-Zahra'));
    expect(find.text('Fatimah Az-Zahra'), findsWidgets);
    await tapWithCursor(tester, find.text('Fatimah Az-Zahra'));
    await settle(tester);
    expect(find.text('Ubah Mahasantri'), findsOneWidget);
    await tapWithCursor(tester, find.text('Batal').last);
    await settle(tester);
    await tapBack(tester);
    await settle(tester);

    // Pengguna & peran: cari lalu buka editor.
    await openAdminSection(tester, 'Pengguna & Peran');
    await typeInto(tester, find.byType(TextField).first, 'fatimah');
    await settle(tester);
    await step(tester, 'mencari pengguna');
    expect(find.text('Ustadzah Fatimah'), findsWidgets);
    await tapWithCursor(tester, find.text('Ustadzah Fatimah').last);
    await settle(tester);
    expect(find.text('Ubah Pengguna'), findsOneWidget);
    expect(find.text('Akun aktif'), findsOneWidget);
    await tapWithCursor(tester, find.text('Batal').last);
    await settle(tester);
    await typeInto(tester, find.byType(TextField).first, '');
    await settle(tester);
    await tapBack(tester);
    await settle(tester);

    // Penugasan musyrifah: tambah cabang B lalu hapus lagi.
    await openAdminSection(tester, 'Penugasan Musyrifah');
    await tapWithCursor(tester, find.byTooltip('Tambah penugasan'));
    await settle(tester);
    await step(tester, 'membuka form penugasan');
    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Ustadzah Fatimah').last);
    await settle(tester);
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang B - Timur').last);
    await settle(tester);
    await tapWithCursor(tester, find.text('Tugaskan'));
    await settle(tester);
    await step(tester, 'menugaskan musyrifah ke cabang B');
    await reveal(tester, find.byTooltip('Hapus penugasan').last);
    await tapWithCursor(tester, find.byTooltip('Hapus penugasan').last);
    await settle(tester);
    expect(find.text('Hapus Penugasan?'), findsOneWidget);
    await tapWithCursor(tester, find.text('Hapus').last);
    await settle(tester);
    await step(tester, 'menghapus penugasan');
    await tapBack(tester);
    await settle(tester);

    // Periode akademik: tambah lalu hapus.
    await openAdminSection(tester, 'Periode Akademik');
    await tapWithCursor(tester, find.byTooltip('Tambah periode'));
    await settle(tester);
    await step(tester, 'membuka form periode');
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama periode'),
      'Semester Genap 2026/2027',
    );
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'menyimpan periode baru');
    await reveal(tester, find.text('Semester Genap 2026/2027'));
    expect(find.text('Semester Genap 2026/2027'), findsWidgets);
    await reveal(tester, find.byTooltip('Hapus periode').last);
    await tapWithCursor(tester, find.byTooltip('Hapus periode').last);
    await settle(tester);
    expect(find.text('Hapus Periode?'), findsOneWidget);
    await tapWithCursor(tester, find.text('Hapus').last);
    await settle(tester);
    await step(tester, 'menghapus periode');
    expect(find.text('Semester Genap 2026/2027'), findsNothing);
    await tapBack(tester);
    await settle(tester);

    // Rubrik: tambah lalu hapus.
    await openAdminSection(tester, 'Rubrik Penilaian');
    expect(find.text('Mumtaz'), findsWidgets);
    await tapWithCursor(tester, find.byTooltip('Tambah rubrik'));
    await settle(tester);
    await step(tester, 'membuka form rubrik');
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<AssessmentCategory>),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text("Tasmi'").last);
    await settle(tester);
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<Predicate>),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Mengulang').last);
    await settle(tester);
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Deskripsi / kriteria'),
      'Rubrik baru E2E untuk tasmi mengulang.',
    );
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nilai minimum'),
      '0',
    );
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nilai maksimum'),
      '69',
    );
    await reveal(tester, find.text('Simpan').last);
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'menyimpan rubrik baru');
    await reveal(tester, find.textContaining('Rubrik baru E2E'));
    expect(find.textContaining('Rubrik baru E2E'), findsWidgets);
    await tapWithCursor(tester, find.textContaining('Rubrik baru E2E').last);
    await settle(tester);
    expect(find.text('Ubah Rubrik'), findsOneWidget);
    await reveal(tester, find.text('Hapus'));
    await tapWithCursor(tester, find.text('Hapus'));
    await settle(tester);
    expect(find.text('Hapus Rubrik?'), findsOneWidget);
    await tapWithCursor(tester, find.text('Hapus').last);
    await settle(tester);
    await step(tester, 'menghapus rubrik');
    await tapBack(tester);
    await settle(tester);

    // Audit log: lihat jejak koreksi dan hapus.
    await openAdminSection(tester, 'Audit Log');
    await step(tester, 'membuka audit log');
    await reveal(tester, find.widgetWithText(ChoiceChip, 'Koreksi'));
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Koreksi'));
    await settle(tester);
    await step(tester, 'filter log koreksi');
    expect(find.textContaining('Koreksi dari E2E admin.'), findsWidgets);
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Hapus'));
    await settle(tester);
    await step(tester, 'filter log penghapusan');
    expect(find.textContaining('Hapus dari E2E admin.'), findsWidgets);
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Semua'));
    await settle(tester);
    await tapBack(tester);
    await settle(tester);
    await tapBack(tester);
    await settle(tester);

    await chapter(tester, 8, 'Profil, Panduan & Keluar');
    await tapNav(tester, 'Profil');
    await step(tester, 'membuka profil admin');
    expect(find.text('Informasi Akun'), findsOneWidget);
    await reveal(tester, find.text('Akses Cabang'));
    expect(find.text('Akses Cabang'), findsOneWidget);

    await reveal(tester, find.byTooltip('Ubah profil'));
    await tapWithCursor(tester, find.byTooltip('Ubah profil'));
    await settle(tester);
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Admin Salima Pratama',
    );
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'mengubah profil admin');
    expect(find.textContaining('berhasil diperbarui'), findsWidgets);

    await openGuideChapter(tester, 'Membuat Cabang');
    await logout(tester);
  });

  // ---------------------------------------------------------------------------
  // MUSYRIFAH — 6 bab tutorial.
  // ---------------------------------------------------------------------------
  testWidgets('Musyrifah: tutorial input, riwayat, perkembangan cabang', (
    tester,
  ) async {
    await startApp(tester);

    await chapter(tester, 1, 'Masuk & Beranda Cabang');
    await login(
      tester,
      email: 'musyrifah@test.local',
      password: 'musyrifah123',
    );
    expect(find.text('Ustadzah Fatimah'), findsWidgets);
    expect(find.text('Manajemen Data'), findsNothing);
    expect(find.textContaining('Cabang A - Pusat'), findsWidgets);
    await step(tester, 'dashboard musyrifah');
    await reveal(tester, find.text('Statistik'));
    expect(find.text('Statistik'), findsOneWidget);

    await chapter(tester, 2, 'Input Penilaian Cabang');
    await openAssessmentForm(tester, 'Ziyadah');
    await fillAssessment(
      tester,
      student: 'Aisyah Nur Fadhilah',
      predicate: 'Mumtaz',
      score: '93',
      notes: 'Setoran dari tutorial musyrifah.',
    );
    await submitAssessment(tester, 'Ziyadah');

    await openAssessmentForm(tester, 'Tahsin');
    await fillAssessment(
      tester,
      student: 'Muhammad Fathan',
      predicate: 'Jayyid',
      score: '78',
      notes: 'Evaluasi tahsin dari tutorial musyrifah.',
    );
    await submitAssessment(tester, 'Tahsin');

    await chapter(tester, 3, 'Riwayat, Filter & Detail');
    await tapNav(tester, 'Riwayat');
    await step(tester, 'membuka riwayat cabang');
    await typeInto(tester, find.byType(TextField).first, 'Muhammad');
    await settle(tester, const Duration(milliseconds: 600));
    expect(find.textContaining('Muhammad Fathan'), findsWidgets);
    await step(tester, 'mencari mahasantri');
    await tapWithCursor(tester, find.byTooltip('Hapus pencarian'));
    await settle(tester);

    await reveal(tester, find.widgetWithText(ChoiceChip, 'Tahsin'));
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Tahsin'));
    await settle(tester);
    await step(tester, 'filter kategori tahsin');

    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(0));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang A - Pusat').last);
    await settle(tester);
    await step(tester, 'filter cabang tugas');
    expect(find.textContaining('Aisyah Nur Fadhilah'), findsWidgets);

    await reveal(tester, find.widgetWithText(ChoiceChip, 'Semua'));
    await tapWithCursor(tester, find.widgetWithText(ChoiceChip, 'Semua'));
    await settle(tester);

    await reveal(tester, find.byType(AssessmentListTile).first);
    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await step(tester, 'membuka detail penilaian');
    expect(find.text('Koreksi'), findsWidgets);
    expect(find.text('Hapus'), findsNothing);

    await reveal(tester, find.text('Koreksi').first);
    await tapWithCursor(tester, find.text('Koreksi').first);
    await settle(tester);
    await step(tester, 'membuka koreksi');
    final musyrifahDialog = find.byType(AlertDialog);
    await typeInto(
      tester,
      find.descendant(
        of: musyrifahDialog,
        matching: find.widgetWithText(TextFormField, 'Nilai numerik'),
      ),
      '88',
    );
    await typeInto(
      tester,
      find.descendant(
        of: musyrifahDialog,
        matching: find.widgetWithText(TextFormField, 'Alasan koreksi (wajib)'),
      ),
      'Koreksi dari E2E musyrifah.',
    );
    await tapWithCursor(tester, find.text('Simpan Koreksi'));
    await settle(tester);
    await step(tester, 'menyimpan koreksi musyrifah');

    await chapter(tester, 4, 'Perkembangan & Perlu Perhatian');
    await tapNav(tester, 'Perkembangan');
    await step(tester, 'membuka perkembangan cabang');
    await reveal(tester, find.text('Perlu Perhatian'));
    expect(find.text('Perlu Perhatian'), findsOneWidget);
    expect(find.text('Posisi Anda'), findsNothing);
    await reveal(tester, find.text('Peringkat Cabang'));
    expect(find.text('Peringkat Cabang'), findsOneWidget);

    await pickProgressFilter(tester, 'Kategori:', 'Ziyadah');
    expect(find.text('Kategori: Ziyadah'), findsOneWidget);
    await pickProgressFilter(tester, 'Cabang:', 'Cabang A - Pusat');
    expect(find.text('Cabang: Cabang A - Pusat'), findsOneWidget);
    await reveal(tester, find.text('Reset'));
    await tapWithCursor(tester, find.text('Reset'));
    await settle(tester);
    await step(tester, 'mengatur ulang filter perkembangan');

    await chapter(tester, 5, 'Rapor Individu & Laporan Cabang');
    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Buat Rapor'));
    await tapWithCursor(tester, find.text('Buat Rapor'));
    await settle(tester);
    await step(tester, 'membuka rapor');
    expect(find.text('Rapor Individu'), findsOneWidget);
    expect(find.text('Laporan Gabungan'), findsOneWidget);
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
    await step(tester, 'memilih mahasantri rapor');
    await reveal(tester, find.byType(DropdownButtonFormField<String>).at(1));
    await tapWithCursor(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await settle(tester);
    await tapWithCursor(tester, find.text('Cabang A - Pusat').last);
    await settle(tester);
    await step(tester, 'memilih cakupan laporan');
    await tapBack(tester);
    await settle(tester);

    await chapter(tester, 6, 'Profil, Panduan & Keluar');
    await tapNav(tester, 'Profil');
    await step(tester, 'membuka profil musyrifah');
    expect(find.text('Informasi Akun'), findsOneWidget);
    await reveal(tester, find.text('Akses Cabang'));
    expect(find.text('Cabang A - Pusat'), findsWidgets);
    expect(find.text('Cabang C - Barat'), findsWidgets);

    await reveal(tester, find.byTooltip('Ubah profil'));
    await tapWithCursor(tester, find.byTooltip('Ubah profil'));
    await settle(tester);
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Ustadzah Fatimah Az-Zahra',
    );
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'mengubah profil musyrifah');
    expect(find.textContaining('berhasil diperbarui'), findsWidgets);

    await openGuideChapter(tester, 'Input Tahsin & Tashih');
    await logout(tester);
  });

  // ---------------------------------------------------------------------------
  // MAHASANTRI — 5 bab tutorial.
  // ---------------------------------------------------------------------------
  testWidgets('Mahasantri: tutorial pribadi, perkembangan, rapor, profil', (
    tester,
  ) async {
    await startApp(tester);

    await chapter(tester, 1, 'Masuk & Beranda Pribadi');
    await login(tester, email: 'santri@test.local', password: 'santri123');
    expect(find.text('Aisyah Nur Fadhilah'), findsWidgets);
    expect(find.text('Manajemen Data'), findsNothing);
    await step(tester, 'dashboard pribadi mahasantri');
    await reveal(tester, find.text('Statistik'));
    expect(find.text('Statistik'), findsOneWidget);
    await reveal(tester, find.text('Akses Cepat'));
    expect(find.text('Riwayat'), findsWidgets);
    await reveal(tester, find.text('Rapor PDF'));
    expect(find.text('Rapor PDF'), findsOneWidget);
    expect(find.text('Lihat Perkembangan'), findsOneWidget);

    await chapter(tester, 2, 'Perkembangan & Posisi Pribadi');
    await tapNav(tester, 'Perkembangan');
    await step(tester, 'membuka perkembangan pribadi');
    await reveal(tester, find.text('Posisi Anda'));
    expect(find.text('Posisi Anda'), findsOneWidget);
    expect(find.text('Perlu Perhatian'), findsNothing);
    expect(find.text('Perbandingan Cabang'), findsNothing);

    await pickProgressFilter(tester, 'Kategori:', 'Ziyadah');
    expect(find.text('Kategori: Ziyadah'), findsOneWidget);
    await reveal(tester, find.text('Posisi Anda'));
    expect(find.text('Posisi Anda'), findsOneWidget);
    await reveal(tester, find.text('Reset'));
    await tapWithCursor(tester, find.text('Reset'));
    await settle(tester);
    await step(tester, 'filter kategori lalu reset');

    await chapter(tester, 3, 'Riwayat & Detail Penilaian');
    await tapNav(tester, 'Riwayat');
    await step(tester, 'membuka riwayat pribadi');
    await typeInto(tester, find.byType(TextField).first, 'Aisyah');
    await settle(tester, const Duration(milliseconds: 600));
    expect(find.textContaining('Aisyah Nur Fadhilah'), findsWidgets);
    await step(tester, 'mencari riwayat sendiri');
    await tapWithCursor(tester, find.byTooltip('Hapus pencarian'));
    await settle(tester);

    await reveal(tester, find.byType(AssessmentListTile).first);
    await tapWithCursor(tester, find.byType(AssessmentListTile).first);
    await settle(tester);
    await step(tester, 'membuka detail penilaian pribadi');
    expect(find.text('Koreksi'), findsNothing);
    expect(find.text('Hapus'), findsNothing);
    await closeSheet(tester);

    await chapter(tester, 4, 'Rapor PDF Pribadi');
    await tapNav(tester, 'Beranda');
    await reveal(tester, find.text('Rapor PDF'));
    await tapWithCursor(tester, find.text('Rapor PDF'));
    await settle(tester);
    await step(tester, 'membuka rapor pribadi');
    expect(find.text('Rapor Individu'), findsOneWidget);
    expect(find.text('Unduh Rapor Individu'), findsOneWidget);
    expect(find.text('Aisyah Nur Fadhilah'), findsWidgets);
    await tapBack(tester);
    await settle(tester);

    await chapter(tester, 5, 'Profil, Panduan & Keluar');
    await tapNav(tester, 'Profil');
    await step(tester, 'membuka profil pribadi');
    expect(find.text('Informasi Akun'), findsOneWidget);
    expect(find.textContaining('santri@test.local'), findsWidgets);
    expect(find.text('A-001'), findsWidgets);

    await tapWithCursor(tester, find.byTooltip('Ubah profil'));
    await settle(tester);
    await typeInto(
      tester,
      find.widgetWithText(TextFormField, 'Nama lengkap'),
      'Aisyah Nur Fadhilah Putri',
    );
    await tapWithCursor(tester, find.text('Simpan').last);
    await settle(tester);
    await step(tester, 'mengubah profil mahasantri');
    expect(find.textContaining('berhasil diperbarui'), findsWidgets);

    await openGuideChapter(tester, 'Melihat Grafik Perkembangan');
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
