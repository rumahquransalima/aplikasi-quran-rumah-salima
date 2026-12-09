import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/progress/domain/progress_analytics.dart';
import 'package:rumah_quran_salima/features/progress/presentation/widgets/branch_comparison_card.dart';

void main() {
  testWidgets('menampilkan rata-rata dan cakupan tiap cabang', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: BranchComparisonCard(
            summaries: [
              BranchSummary(
                branchId: 'b1',
                branchName: 'Cabang A',
                assessmentCount: 12,
                studentCount: 8,
                averageScore: 85.5,
                rosterCount: 10,
              ),
              BranchSummary(
                branchId: 'b2',
                branchName: 'Cabang B',
                assessmentCount: 4,
                studentCount: 2,
                averageScore: 78,
                rosterCount: 6,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Perbandingan Cabang'), findsOneWidget);
    expect(find.text('Cabang A'), findsOneWidget);
    expect(find.text('85.50'), findsOneWidget);
    expect(find.textContaining('8 dari 10 santri'), findsOneWidget);
  });

  testWidgets('menampilkan empty state saat tidak ada data cabang', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: BranchComparisonCard(summaries: [])),
      ),
    );

    expect(find.text('Belum ada data cabang pada filter ini.'), findsOneWidget);
  });
}
