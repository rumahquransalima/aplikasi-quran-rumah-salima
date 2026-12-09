import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/progress/presentation/widgets/progress_filter_bar.dart';

void main() {
  testWidgets('menampilkan label aktif dan memanggil callback', (tester) async {
    var periodTapped = false;
    var categoryTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProgressFilterBar(
            periodLabel: 'Semester Ganjil 2026/2027',
            onPeriodTap: () => periodTapped = true,
            branchLabel: 'Semua cabang',
            onBranchTap: () {},
            categoryLabel: 'Semua kategori',
            onCategoryTap: () => categoryTapped = true,
            hasActiveFilters: true,
            onReset: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Semester Ganjil'), findsOneWidget);
    expect(find.textContaining('Semua cabang'), findsOneWidget);
    expect(find.textContaining('Semua kategori'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    await tester.tap(find.textContaining('Semester Ganjil'));
    expect(periodTapped, isTrue);

    await tester.scrollUntilVisible(
      find.textContaining('Semua kategori'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('Semua kategori'));
    expect(categoryTapped, isTrue);
  });

  testWidgets('menyembunyikan chip cabang dan tombol reset', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProgressFilterBar(
            periodLabel: 'Semester Ganjil 2026/2027',
            onPeriodTap: () {},
            categoryLabel: 'Semua kategori',
            onCategoryTap: () {},
            hasActiveFilters: false,
            onReset: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Cabang:'), findsNothing);
    expect(find.text('Reset'), findsNothing);
  });

  testWidgets('bottom sheet mengembalikan opsi yang dipilih', (tester) async {
    String? result;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showProgressFilterSheet<String>(
                context: context,
                title: 'Pilih periode',
                selected: 'semua',
                options: const [
                  ProgressFilterOption(value: 'semua', label: 'Semua periode'),
                  ProgressFilterOption(value: 'p1', label: 'Semester Ganjil'),
                ],
              );
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih periode'), findsOneWidget);

    await tester.tap(find.text('Semester Ganjil'));
    await tester.pumpAndSettle();
    expect(result, 'p1');
  });
}
