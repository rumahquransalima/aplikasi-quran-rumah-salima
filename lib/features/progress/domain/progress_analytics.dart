import '../../assessment/domain/assessment.dart';
import '../../assessment/domain/student_option.dart';

/// Satu titik data tren bulanan.
class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.month,
    required this.assessmentCount,
    this.averageScore,
  });

  final DateTime month;
  final int assessmentCount;
  final double? averageScore;
}

/// Satu baris peringkat mahasantri berdasarkan rata-rata nilai numerik.
class StudentRankingEntry {
  const StudentRankingEntry({
    required this.studentId,
    required this.studentName,
    required this.assessmentCount,
    required this.averageScore,
  });

  final String studentId;
  final String studentName;
  final int assessmentCount;
  final double averageScore;
}

/// Perbandingan agregat dua periode akademik.
class PeriodComparison {
  const PeriodComparison({
    required this.currentCount,
    required this.previousCount,
    this.currentAverage,
    this.previousAverage,
  });

  final int currentCount;
  final int previousCount;
  final double? currentAverage;
  final double? previousAverage;

  int get countDelta => currentCount - previousCount;

  double? get averageDelta {
    if (currentAverage == null || previousAverage == null) {
      return null;
    }
    return currentAverage! - previousAverage!;
  }
}

/// Ringkasan agregat satu cabang untuk perbandingan lintas cabang.
class BranchSummary {
  const BranchSummary({
    required this.branchId,
    required this.branchName,
    required this.assessmentCount,
    required this.studentCount,
    required this.averageScore,
    this.rosterCount,
  });

  final String branchId;
  final String branchName;
  final int assessmentCount;
  final int studentCount;
  final double? averageScore;

  /// Jumlah santri aktif di cabang saat ini, bila diketahui.
  final int? rosterCount;

  /// Proporsi santri yang sudah dinilai pada filter ini.
  double? get coverage {
    final total = rosterCount;
    if (total == null || total == 0) {
      return null;
    }
    return studentCount / total;
  }
}

/// Alasan seorang mahasantri masuk daftar perlu perhatian.
enum AttentionReason { declining, lowScore, notAssessed, stale }

/// Satu baris perhatian musyrifah/admin untuk seorang mahasantri.
class StudentAttentionEntry {
  const StudentAttentionEntry({
    required this.studentId,
    required this.studentName,
    required this.branchName,
    required this.reason,
    this.averageScore,
    this.delta,
    this.lastAssessmentDate,
    this.assessmentCount = 0,
  });

  final String studentId;
  final String studentName;
  final String branchName;
  final AttentionReason reason;
  final double? averageScore;
  final double? delta;
  final DateTime? lastAssessmentDate;
  final int assessmentCount;
}

/// Perhitungan statistik grafik yang bebas dari widget agar dapat diuji.
abstract final class ProgressAnalytics {
  /// Peringkat dihitung hanya dari penilaian bernilai numerik. Mahasantri
  /// tanpa nilai tidak ditampilkan agar tidak menyesatkan.
  static List<StudentRankingEntry> ranking(
    Iterable<Assessment> assessments, {
    int limit = 10,
  }) {
    final grouped = <String, List<Assessment>>{};
    for (final assessment in assessments) {
      grouped
          .putIfAbsent(assessment.studentId, () => [])
          .add(assessment);
    }

    final entries = <StudentRankingEntry>[];
    for (final row in grouped.entries) {
      final scores = row.value
          .map((assessment) => assessment.numericScore)
          .whereType<double>()
          .toList();
      if (scores.isEmpty) {
        continue;
      }
      entries.add(
        StudentRankingEntry(
          studentId: row.key,
          studentName: row.value.first.studentName,
          assessmentCount: row.value.length,
          averageScore: scores.reduce((a, b) => a + b) / scores.length,
        ),
      );
    }

    entries.sort((a, b) {
      final byAverage = b.averageScore.compareTo(a.averageScore);
      if (byAverage != 0) {
        return byAverage;
      }
      final byCount = b.assessmentCount.compareTo(a.assessmentCount);
      if (byCount != 0) {
        return byCount;
      }
      return a.studentName.compareTo(b.studentName);
    });

    return entries.take(limit).toList(growable: false);
  }

  static PeriodComparison comparePeriods({
    required Iterable<Assessment> current,
    required Iterable<Assessment> previous,
  }) {
    final currentList = current.toList(growable: false);
    final previousList = previous.toList(growable: false);

    return PeriodComparison(
      currentCount: currentList.length,
      previousCount: previousList.length,
      currentAverage: averageScore(currentList),
      previousAverage: averageScore(previousList),
    );
  }

  static List<MonthlyTrendPoint> monthlyTrend(
    Iterable<Assessment> assessments, {
    int months = 6,
    DateTime? now,
  }) {
    final anchor = now ?? DateTime.now();
    final result = <MonthlyTrendPoint>[];

    for (var offset = months - 1; offset >= 0; offset--) {
      final month = DateTime(anchor.year, anchor.month - offset);
      final rows = assessments.where(
        (assessment) =>
            assessment.assessmentDate.year == month.year &&
            assessment.assessmentDate.month == month.month,
      );
      final scores = rows
          .map((assessment) => assessment.numericScore)
          .whereType<double>()
          .toList();

      result.add(
        MonthlyTrendPoint(
          month: month,
          assessmentCount: rows.length,
          averageScore: scores.isEmpty
              ? null
              : scores.reduce((a, b) => a + b) / scores.length,
        ),
      );
    }

    return result;
  }

  static Map<Predicate, int> predicateDistribution(
    Iterable<Assessment> assessments,
  ) {
    final counts = <Predicate, int>{};
    for (final assessment in assessments) {
      final predicate = assessment.predicate;
      if (predicate != null) {
        counts[predicate] = (counts[predicate] ?? 0) + 1;
      }
    }
    return counts;
  }

  static Map<AssessmentCategory, int> categoryCounts(
    Iterable<Assessment> assessments,
  ) {
    final counts = <AssessmentCategory, int>{};
    for (final assessment in assessments) {
      counts[assessment.category] =
          (counts[assessment.category] ?? 0) + 1;
    }
    return counts;
  }

  /// Rata-rata nilai numerik per kategori, mengabaikan baris tanpa nilai.
  static Map<AssessmentCategory, double> categoryAverages(
    Iterable<Assessment> assessments,
  ) {
    final grouped = <AssessmentCategory, List<double>>{};
    for (final assessment in assessments) {
      final score = assessment.numericScore;
      if (score == null) {
        continue;
      }
      grouped.putIfAbsent(assessment.category, () => []).add(score);
    }

    return {
      for (final entry in grouped.entries)
        entry.key: entry.value.reduce((a, b) => a + b) / entry.value.length,
    };
  }

  static double? averageScore(Iterable<Assessment> assessments) {
    final scores = assessments
        .map((assessment) => assessment.numericScore)
        .whereType<double>()
        .toList();
    if (scores.isEmpty) {
      return null;
    }
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  /// Mengelompokkan penilaian per snapshot cabang penilaian.
  static List<BranchSummary> branchSummaries(
    Iterable<Assessment> assessments, {
    Map<String, int> rosterCounts = const {},
  }) {
    final grouped = <String, List<Assessment>>{};
    for (final assessment in assessments) {
      grouped
          .putIfAbsent(assessment.branchId, () => [])
          .add(assessment);
    }

    final summaries = <BranchSummary>[];
    for (final entry in grouped.entries) {
      final rows = entry.value;
      summaries.add(
        BranchSummary(
          branchId: entry.key,
          branchName: rows.first.branchName,
          assessmentCount: rows.length,
          studentCount: rows.map((row) => row.studentId).toSet().length,
          averageScore: averageScore(rows),
          rosterCount: rosterCounts[entry.key],
        ),
      );
    }

    summaries.sort((first, second) {
      final firstScore = first.averageScore;
      final secondScore = second.averageScore;
      if (firstScore != null && secondScore == null) {
        return -1;
      }
      if (firstScore == null && secondScore != null) {
        return 1;
      }
      if (firstScore != null && secondScore != null) {
        final byScore = secondScore.compareTo(firstScore);
        if (byScore != 0) {
          return byScore;
        }
      }
      return first.branchName.toLowerCase().compareTo(
        second.branchName.toLowerCase(),
      );
    });

    return summaries;
  }

  /// Jangkar grafik tren: akhir periode, data terbaru, atau waktu sekarang.
  static DateTime trendAnchor({
    required Iterable<Assessment> assessments,
    DateTime? periodEnd,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    if (periodEnd != null) {
      return periodEnd.isAfter(clock) ? clock : periodEnd;
    }

    DateTime? latest;
    for (final assessment in assessments) {
      if (latest == null || assessment.assessmentDate.isAfter(latest)) {
        latest = assessment.assessmentDate;
      }
    }
    return latest ?? clock;
  }

  /// Mendeteksi mahasantri yang perlu perhatian pada filter yang aktif.
  ///
  /// Setiap santri hanya mendapat satu alasan, dengan prioritas
  /// menurun → nilai rendah → belum dinilai → sudah lama tidak dinilai.
  static List<StudentAttentionEntry> studentsNeedingAttention({
    required Iterable<Assessment> current,
    required Iterable<Assessment> previous,
    required Iterable<StudentOption> roster,
    String? branchId,
    DateTime? now,
    double lowScoreThreshold = 75,
    double declineThreshold = 5,
    int staleDays = 30,
    int limit = 5,
  }) {
    final anchor = now ?? DateTime.now();

    final currentByStudent = <String, List<Assessment>>{};
    for (final assessment in current) {
      currentByStudent
          .putIfAbsent(assessment.studentId, () => [])
          .add(assessment);
    }
    final previousByStudent = <String, List<Assessment>>{};
    for (final assessment in previous) {
      previousByStudent
          .putIfAbsent(assessment.studentId, () => [])
          .add(assessment);
    }

    final entries = <StudentAttentionEntry>[];
    for (final student in roster) {
      if (!student.isActive) {
        continue;
      }
      if (branchId != null && student.branchId != branchId) {
        continue;
      }

      final currentRows = currentByStudent[student.id] ?? const <Assessment>[];
      final previousRows =
          previousByStudent[student.id] ?? const <Assessment>[];
      final average = averageScore(currentRows);
      final previousAverage = averageScore(previousRows);

      DateTime? last;
      for (final row in currentRows) {
        if (last == null || row.assessmentDate.isAfter(last)) {
          last = row.assessmentDate;
        }
      }

      final delta = average != null && previousAverage != null
          ? average - previousAverage
          : null;

      AttentionReason? reason;
      if (currentRows.isNotEmpty &&
          delta != null &&
          delta <= -declineThreshold) {
        reason = AttentionReason.declining;
      } else if (average != null && average < lowScoreThreshold) {
        reason = AttentionReason.lowScore;
      } else if (currentRows.isEmpty) {
        reason = AttentionReason.notAssessed;
      } else if (last != null &&
          anchor.difference(last).inDays > staleDays) {
        reason = AttentionReason.stale;
      }

      if (reason == null) {
        continue;
      }

      entries.add(
        StudentAttentionEntry(
          studentId: student.id,
          studentName: student.fullName,
          branchName: student.branchName,
          reason: reason,
          averageScore: average,
          delta: delta,
          lastAssessmentDate: last,
          assessmentCount: currentRows.length,
        ),
      );
    }

    entries.sort((first, second) {
      final byReason = first.reason.index.compareTo(second.reason.index);
      if (byReason != 0) {
        return byReason;
      }
      switch (first.reason) {
        case AttentionReason.declining:
          final firstDelta = first.delta ?? 0;
          final secondDelta = second.delta ?? 0;
          final byDelta = firstDelta.compareTo(secondDelta);
          if (byDelta != 0) {
            return byDelta;
          }
        case AttentionReason.lowScore:
          final firstScore = first.averageScore ?? double.infinity;
          final secondScore = second.averageScore ?? double.infinity;
          final byScore = firstScore.compareTo(secondScore);
          if (byScore != 0) {
            return byScore;
          }
        case AttentionReason.notAssessed:
          final byName = first.studentName.toLowerCase().compareTo(
            second.studentName.toLowerCase(),
          );
          if (byName != 0) {
            return byName;
          }
        case AttentionReason.stale:
          final firstDate = first.lastAssessmentDate ?? anchor;
          final secondDate = second.lastAssessmentDate ?? anchor;
          final byDate = firstDate.compareTo(secondDate);
          if (byDate != 0) {
            return byDate;
          }
      }
      return first.studentName.compareTo(second.studentName);
    });

    return entries.take(limit).toList(growable: false);
  }

  static Predicate? dominantPredicate(Iterable<Assessment> assessments) {
    final counts = predicateDistribution(assessments);
    if (counts.isEmpty) {
      return null;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }
}
