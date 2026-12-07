/// Posisi pribadi mahasantri dalam kohort cabangnya.
///
/// Hanya berisi agregat; tidak pernah memuat nama atau nilai santri lain.
class StudentProgressPosition {
  const StudentProgressPosition({
    required this.position,
    required this.totalStudents,
    this.averageScore,
    this.cohortAverage,
  });

  final int position;
  final int totalStudents;
  final double? averageScore;
  final double? cohortAverage;

  bool get hasRank => position > 0 && totalStudents > 0;

  /// Membaca satu baris hasil RPC `get_my_progress_position`.
  ///
  /// Mengembalikan `null` bila tidak ada peringkat yang bisa ditampilkan.
  static StudentProgressPosition? fromRpcRow(Map<String, dynamic> row) {
    final position = _asNum(row['position']);
    final total = _asNum(row['total_students']);
    if (position == null || total == null || total <= 0) {
      return null;
    }

    return StudentProgressPosition(
      position: position.toInt(),
      totalStudents: total.toInt(),
      averageScore: _asNum(row['average_score'])?.toDouble(),
      cohortAverage: _asNum(row['cohort_average'])?.toDouble(),
    );
  }

  static num? _asNum(Object? value) {
    if (value is num) {
      return value;
    }
    if (value is String) {
      return num.tryParse(value);
    }
    return null;
  }
}
