import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/features/progress/domain/student_progress_position.dart';

void main() {
  test('fromRpcRow membaca angka dan menolak baris tanpa peringkat', () {
    final position = StudentProgressPosition.fromRpcRow({
      'position': 3,
      'total_students': 24,
      'average_score': 85.5,
      'cohort_average': 80,
    });

    expect(position!.position, 3);
    expect(position.totalStudents, 24);
    expect(position.averageScore, 85.5);
    expect(position.cohortAverage, 80);
    expect(position.hasRank, isTrue);
    expect(
      StudentProgressPosition.fromRpcRow({
        'position': null,
        'total_students': 0,
      }),
      isNull,
    );
  });

  test('fromRpcRow menerima angka yang dikirim sebagai string', () {
    final position = StudentProgressPosition.fromRpcRow({
      'position': '2',
      'total_students': '5',
      'average_score': '83.50',
      'cohort_average': null,
    });

    expect(position!.position, 2);
    expect(position.totalStudents, 5);
    expect(position.averageScore, 83.5);
    expect(position.cohortAverage, isNull);
  });
}
