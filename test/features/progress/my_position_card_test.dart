import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/progress/domain/student_progress_position.dart';
import 'package:rumah_quran_salima/features/progress/presentation/widgets/my_position_card.dart';

void main() {
  testWidgets('menampilkan peringkat dan rata-rata tanpa nama santri lain', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: MyPositionCard(
            position: StudentProgressPosition(
              position: 2,
              totalStudents: 2,
              averageScore: 83.5,
              cohortAverage: 87.75,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Posisi Anda'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.textContaining('dari 2 mahasantri'), findsOneWidget);
    expect(find.text('83.50'), findsOneWidget);
    expect(find.text('87.75'), findsOneWidget);
    expect(find.textContaining('Aisyah'), findsNothing);
  });

  testWidgets('menampilkan pesan saat belum ada nilai numerik', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: MyPositionCard(position: null)),
      ),
    );

    expect(find.textContaining('Belum ada nilai numerik'), findsOneWidget);
  });
}
