import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/progress/domain/progress_analytics.dart';
import 'package:rumah_quran_salima/features/progress/presentation/widgets/attention_card.dart';

void main() {
  testWidgets('menampilkan nama, alasan, dan nilai', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: AttentionCard(
            periodLabel: 'Semester Ganjil',
            entries: [
              StudentAttentionEntry(
                studentId: 's1',
                studentName: 'Aisyah',
                branchName: 'Cabang A',
                reason: AttentionReason.declining,
                averageScore: 70,
                delta: -10,
                assessmentCount: 3,
              ),
              StudentAttentionEntry(
                studentId: 's2',
                studentName: 'Fatimah',
                branchName: 'Cabang A',
                reason: AttentionReason.lowScore,
                averageScore: 65,
                assessmentCount: 2,
              ),
              StudentAttentionEntry(
                studentId: 's3',
                studentName: 'Khadijah',
                branchName: 'Cabang A',
                reason: AttentionReason.notAssessed,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Perlu Perhatian'), findsOneWidget);
    expect(find.text('Aisyah'), findsOneWidget);
    expect(find.textContaining('Turun 10'), findsOneWidget);
    expect(find.text('Nilai rendah'), findsOneWidget);
    expect(find.text('Belum dinilai'), findsOneWidget);
  });

  testWidgets('menampilkan pesan positif saat tidak ada yang perlu perhatian', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: AttentionCard(entries: [])),
      ),
    );

    expect(find.textContaining('terpantau baik'), findsOneWidget);
  });
}
