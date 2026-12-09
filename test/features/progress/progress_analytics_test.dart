import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment.dart';
import 'package:rumah_quran_salima/features/assessment/domain/student_option.dart';
import 'package:rumah_quran_salima/features/progress/domain/progress_analytics.dart';

Assessment _assessment({
  required DateTime date,
  Predicate? predicate,
  double? score,
  AssessmentCategory category = AssessmentCategory.ziyadah,
  String id = 'a',
  String studentId = 's1',
  String studentName = 'Aisyah',
  String branchId = 'b1',
  String branchName = 'Cabang 1',
}) {
  return Assessment(
    id: id,
    studentId: studentId,
    studentName: studentName,
    branchId: branchId,
    branchName: branchName,
    evaluatorId: 'u1',
    evaluatorName: 'Musyrifah',
    category: category,
    assessmentDate: date,
    predicate: predicate,
    numericScore: score,
    createdAt: date,
  );
}

StudentOption _student(
  String id,
  String name, {
  String branchId = 'b1',
  bool isActive = true,
}) {
  return StudentOption(
    id: id,
    fullName: name,
    branchId: branchId,
    branchName: 'Cabang 1',
    isActive: isActive,
  );
}

void main() {
  group('ProgressAnalytics.monthlyTrend', () {
    test('mengelompokkan penilaian per bulan dan mengabaikan bulan kosong', () {
      final trend = ProgressAnalytics.monthlyTrend(
        [
          _assessment(
            id: '1',
            date: DateTime(2026, 11, 2),
            score: 80,
            predicate: Predicate.jayyid,
          ),
          _assessment(
            id: '2',
            date: DateTime(2026, 11, 20),
            score: 90,
            predicate: Predicate.mumtaz,
          ),
          _assessment(
            id: '3',
            date: DateTime(2026, 9, 5),
            score: 70,
            predicate: Predicate.mengulang,
          ),
        ],
        months: 3,
        now: DateTime(2026, 11, 14),
      );

      expect(trend, hasLength(3));
      expect(trend[0].month, DateTime(2026, 9));
      expect(trend[0].assessmentCount, 1);
      expect(trend[0].averageScore, 70);

      expect(trend[1].month, DateTime(2026, 10));
      expect(trend[1].assessmentCount, 0);
      expect(trend[1].averageScore, isNull);

      expect(trend[2].month, DateTime(2026, 11));
      expect(trend[2].assessmentCount, 2);
      expect(trend[2].averageScore, 85);
    });

    test('rata-rata hanya dihitung dari penilaian bernilai numerik', () {
      final trend = ProgressAnalytics.monthlyTrend(
        [
          _assessment(id: '1', date: DateTime(2026, 11, 1), score: 60),
          _assessment(
            id: '2',
            date: DateTime(2026, 11, 2),
            predicate: Predicate.jayyid,
          ),
        ],
        months: 1,
        now: DateTime(2026, 11, 14),
      );

      expect(trend.single.assessmentCount, 2);
      expect(trend.single.averageScore, 60);
    });
  });

  test('predicateDistribution dan dominantPredicate menghitung dengan benar', () {
    final assessments = [
      _assessment(id: '1', date: DateTime(2026, 11), predicate: Predicate.jayyid),
      _assessment(id: '2', date: DateTime(2026, 11), predicate: Predicate.jayyid),
      _assessment(id: '3', date: DateTime(2026, 11), predicate: Predicate.mumtaz),
      _assessment(id: '4', date: DateTime(2026, 11)),
    ];

    final distribution = ProgressAnalytics.predicateDistribution(assessments);

    expect(distribution[Predicate.jayyid], 2);
    expect(distribution[Predicate.mumtaz], 1);
    expect(distribution.containsKey(Predicate.mengulang), isFalse);
    expect(
      ProgressAnalytics.dominantPredicate(assessments),
      Predicate.jayyid,
    );
  });

  test('ranking mengurutkan rata-rata dan mengabaikan tanpa nilai', () {
    final ranking = ProgressAnalytics.ranking([
      _assessment(
        id: '1',
        date: DateTime(2026, 11),
        score: 80,
        studentId: 's1',
        studentName: 'Aisyah',
      ),
      _assessment(
        id: '2',
        date: DateTime(2026, 11),
        score: 90,
        studentId: 's2',
        studentName: 'Fatimah',
      ),
      _assessment(
        id: '3',
        date: DateTime(2026, 11),
        score: 85,
        studentId: 's2',
        studentName: 'Fatimah',
      ),
      _assessment(
        id: '4',
        date: DateTime(2026, 11),
        predicate: Predicate.jayyid,
        studentId: 's3',
        studentName: 'Khadijah',
      ),
    ]);

    expect(ranking.map((entry) => entry.studentName), ['Fatimah', 'Aisyah']);
    expect(ranking.first.averageScore, 87.5);
    expect(ranking.first.assessmentCount, 2);
  });

  test('categoryAverages menghitung rata-rata per kategori tanpa nilai nol', () {
    final averages = ProgressAnalytics.categoryAverages([
      _assessment(id: '1', date: DateTime(2026, 11), score: 80),
      _assessment(id: '2', date: DateTime(2026, 11), score: 90),
      _assessment(
        id: '3',
        date: DateTime(2026, 11),
        score: 70,
        category: AssessmentCategory.tahsin,
      ),
      _assessment(
        id: '4',
        date: DateTime(2026, 11),
        predicate: Predicate.jayyid,
        category: AssessmentCategory.murojaah,
      ),
    ]);

    expect(averages[AssessmentCategory.ziyadah], 85);
    expect(averages[AssessmentCategory.tahsin], 70);
    expect(averages.containsKey(AssessmentCategory.murojaah), isFalse);
  });

  test('comparePeriods menghitung selisih jumlah dan rata-rata', () {
    final comparison = ProgressAnalytics.comparePeriods(
      current: [
        _assessment(id: '1', date: DateTime(2026, 11), score: 90),
        _assessment(id: '2', date: DateTime(2026, 11), score: 80),
      ],
      previous: [
        _assessment(id: '3', date: DateTime(2026, 10), score: 70),
      ],
    );

    expect(comparison.currentCount, 2);
    expect(comparison.previousCount, 1);
    expect(comparison.countDelta, 1);
    expect(comparison.currentAverage, 85);
    expect(comparison.previousAverage, 70);
    expect(comparison.averageDelta, 15);
  });

  test('categoryCounts menghitung seluruh kategori termasuk yang kosong', () {
    final counts = ProgressAnalytics.categoryCounts([
      _assessment(
        id: '1',
        date: DateTime(2026, 11),
        category: AssessmentCategory.tahsin,
      ),
      _assessment(
        id: '2',
        date: DateTime(2026, 11),
        category: AssessmentCategory.tahsin,
      ),
      _assessment(
        id: '3',
        date: DateTime(2026, 11),
        category: AssessmentCategory.murojaah,
      ),
    ]);

    expect(counts[AssessmentCategory.tahsin], 2);
    expect(counts[AssessmentCategory.murojaah], 1);
    expect(counts[AssessmentCategory.ziyadah], isNull);
  });

  test(
    'branchSummaries mengelompokkan per cabang, menghitung cakupan, dan mengurutkan rata-rata',
    () {
      final rows = [
        _assessment(
          id: '1',
          date: DateTime(2026, 11),
          score: 80,
          branchId: 'b1',
          branchName: 'Cabang A',
        ),
        _assessment(
          id: '2',
          date: DateTime(2026, 11),
          score: 90,
          branchId: 'b1',
          branchName: 'Cabang A',
          studentId: 's2',
          studentName: 'Fatimah',
        ),
        _assessment(
          id: '3',
          date: DateTime(2026, 11),
          score: 95,
          branchId: 'b2',
          branchName: 'Cabang B',
          studentId: 's3',
          studentName: 'Khadijah',
        ),
      ];

      final result = ProgressAnalytics.branchSummaries(
        rows,
        rosterCounts: const {'b1': 4, 'b2': 2},
      );

      expect(result.map((entry) => entry.branchName), ['Cabang B', 'Cabang A']);
      expect(result[0].averageScore, 95);
      expect(result[1].averageScore, 85);
      expect(result[1].studentCount, 2);
      expect(result[1].assessmentCount, 2);
      expect(result[1].coverage, 0.5);
    },
  );

  test(
    'branchSummaries menaruh cabang tanpa nilai numerik di akhir dan coverage null tanpa roster',
    () {
      final rows = [
        _assessment(
          id: '1',
          date: DateTime(2026, 11),
          branchId: 'b1',
          branchName: 'Cabang A',
        ),
        _assessment(
          id: '2',
          date: DateTime(2026, 11),
          score: 80,
          branchId: 'b2',
          branchName: 'Cabang B',
          studentId: 's2',
          studentName: 'Fatimah',
        ),
      ];

      final result = ProgressAnalytics.branchSummaries(rows);

      expect(result.map((entry) => entry.branchId), ['b2', 'b1']);
      expect(result[0].averageScore, 80);
      expect(result[1].averageScore, isNull);
      expect(result[1].coverage, isNull);
    },
  );

  test('trendAnchor mengikuti periode, data terbaru, atau jam sekarang', () {
    final now = DateTime(2026, 12, 7);
    final rows = [
      _assessment(id: '1', date: DateTime(2026, 9, 10)),
      _assessment(id: '2', date: DateTime(2026, 11, 20)),
    ];

    expect(
      ProgressAnalytics.trendAnchor(
        assessments: rows,
        periodEnd: DateTime(2026, 12, 31),
        now: now,
      ),
      now,
    );
    expect(
      ProgressAnalytics.trendAnchor(
        assessments: rows,
        periodEnd: DateTime(2026, 6, 30),
        now: now,
      ),
      DateTime(2026, 6, 30),
    );
    expect(
      ProgressAnalytics.trendAnchor(assessments: rows, now: now),
      DateTime(2026, 11, 20),
    );
    expect(
      ProgressAnalytics.trendAnchor(assessments: const [], now: now),
      now,
    );
  });

  test('menurun mengalahkan nilai rendah dan menghitung delta', () {
    final result = ProgressAnalytics.studentsNeedingAttention(
      current: [
        _assessment(
          id: '1',
          date: DateTime(2026, 11),
          score: 70,
          studentId: 's1',
          studentName: 'Aisyah',
        ),
      ],
      previous: [
        _assessment(
          id: '2',
          date: DateTime(2026, 10),
          score: 80,
          studentId: 's1',
          studentName: 'Aisyah',
        ),
      ],
      roster: [_student('s1', 'Aisyah')],
      now: DateTime(2026, 12, 7),
    );

    expect(result.single.reason, AttentionReason.declining);
    expect(result.single.delta, -10);
  });

  test('nilai rendah, belum dinilai, dan lama tidak dinilai memakai prioritas benar', () {
    final result = ProgressAnalytics.studentsNeedingAttention(
      current: [
        _assessment(
          id: '1',
          date: DateTime(2026, 11),
          score: 70,
          studentId: 's1',
          studentName: 'Aisyah',
        ),
        _assessment(
          id: '2',
          date: DateTime(2025, 1, 1),
          score: 90,
          studentId: 's3',
          studentName: 'Khadijah',
        ),
      ],
      previous: const [],
      roster: [
        _student('s1', 'Aisyah'),
        _student('s2', 'Fatimah'),
        _student('s3', 'Khadijah'),
      ],
      now: DateTime(2026, 12, 7),
    );

    expect(result.map((entry) => entry.reason), [
      AttentionReason.lowScore,
      AttentionReason.notAssessed,
      AttentionReason.stale,
    ]);
  });

  test('mengabaikan santri nonaktif dan cabang lain, serta membatasi lima', () {
    final roster = [
      for (var index = 0; index < 7; index++)
        _student('s$index', 'Santri $index'),
      _student('inactive', 'Nonaktif', isActive: false),
      _student('other', 'Cabang Lain', branchId: 'b2'),
    ];

    final result = ProgressAnalytics.studentsNeedingAttention(
      current: const [],
      previous: const [],
      roster: roster,
      branchId: 'b1',
      now: DateTime(2026, 12, 7),
    );

    expect(result, hasLength(5));
    expect(
      result.every((entry) => entry.reason == AttentionReason.notAssessed),
      isTrue,
    );
    expect(result.any((entry) => entry.studentId == 'inactive'), isFalse);
    expect(result.any((entry) => entry.studentId == 'other'), isFalse);
  });
}
