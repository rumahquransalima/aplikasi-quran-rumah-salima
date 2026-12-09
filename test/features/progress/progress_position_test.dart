import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment.dart';

import '../../../integration_test/support/fake_backend.dart';

void main() {
  test('posisi mahasantri dihitung dari rekan satu cabang', () async {
    final backend = FakeBackend()..currentUserId = 'u-santri';
    final repository = FakeAssessmentRepository(backend);

    final position = await repository.fetchMyProgressPosition();

    expect(position, isNotNull);
    expect(position!.position, 2);
    expect(position.totalStudents, 2);
    expect(position.averageScore, closeTo(83.5, 0.001));
    expect(position.cohortAverage, closeTo(87.75, 0.001));
  });

  test('filter kategori mengecualikan rekan tanpa nilai kategori itu', () async {
    final backend = FakeBackend()..currentUserId = 'u-santri';
    final repository = FakeAssessmentRepository(backend);

    final position = await repository.fetchMyProgressPosition(
      category: AssessmentCategory.ziyadah,
    );

    expect(position!.position, 1);
    expect(position.totalStudents, 1);
    expect(position.averageScore, 95);
  });

  test('pengguna tanpa baris students tidak punya posisi', () async {
    final backend = FakeBackend()..currentUserId = 'u-musyrifah';
    final repository = FakeAssessmentRepository(backend);

    expect(await repository.fetchMyProgressPosition(), isNull);
  });
}
