/// Tujuan navigasi dari satu bab panduan ke layar asli aplikasi.
enum GuideTarget {
  homeTab,
  historyTab,
  progressTab,
  profileTab,
  assessmentFormZiyadah,
  assessmentFormMurojaah,
  assessmentFormTahsin,
  assessmentFormTashih,
  assessmentFormTasmi,
  assessmentFormJuziah,
  report,
  adminHub,
  adminBranches,
  adminStudents,
  adminUsers,
  adminAssignments,
  adminPeriods,
  adminRubrics,
  auditLog,
}

/// Satu bab panduan yang ditampilkan berurutan.
class GuideChapter {
  const GuideChapter({
    required this.id,
    required this.title,
    required this.goal,
    required this.steps,
    this.tip,
    this.target,
  });

  final String id;
  final String title;
  final String goal;
  final List<String> steps;
  final String? tip;
  final GuideTarget? target;
}
