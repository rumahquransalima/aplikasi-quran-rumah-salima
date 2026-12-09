import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/di/repository_overrides.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/assessment/data/assessment_repository.dart';
import 'package:rumah_quran_salima/features/assessment/domain/academic_period.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment_rubric.dart';
import 'package:rumah_quran_salima/features/assessment/domain/audit_log_entry.dart';
import 'package:rumah_quran_salima/features/assessment/domain/dashboard_stats.dart';
import 'package:rumah_quran_salima/features/assessment/domain/student_option.dart';
import 'package:rumah_quran_salima/features/progress/domain/student_progress_position.dart';
import 'package:rumah_quran_salima/features/auth/domain/app_user.dart';
import 'package:rumah_quran_salima/features/auth/domain/user_role.dart';
import 'package:rumah_quran_salima/features/dashboard/presentation/main_shell_screen.dart';
import 'package:rumah_quran_salima/features/guide/data/guide_progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    RepositoryOverrides.assessment = _FakeAssessmentRepository();
  });

  tearDown(RepositoryOverrides.reset);

  testWidgets('intro muncul sekali dan tidak muncul lagi setelah ditutup', (
    tester,
  ) async {
    final store = GuideProgressStore();
    final user = _user();

    await tester.pumpWidget(_shell(user, store));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang, Aisyah'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang, Aisyah'), findsNothing);
    expect(await store.hasSeenIntro(user.id), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_shell(user, store));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang, Aisyah'), findsNothing);
  });

  testWidgets('intro tidak tampil untuk user yang sudah melihatnya', (
    tester,
  ) async {
    final store = GuideProgressStore();
    final user = _user();
    await store.markIntroSeen(user.id);

    await tester.pumpWidget(_shell(user, store));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang, Aisyah'), findsNothing);
  });

  testWidgets('enableFirstRunGuide=false tidak menampilkan intro', (
    tester,
  ) async {
    final store = GuideProgressStore();
    final user = _user();

    await tester.pumpWidget(_shell(user, store, enableFirstRunGuide: false));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang, Aisyah'), findsNothing);
    expect(await store.hasSeenIntro(user.id), isFalse);
  });
}

Widget _shell(
  AppUser user,
  GuideProgressStore store, {
  bool enableFirstRunGuide = true,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: MainShellScreen(
      user: user,
      enableFirstRunGuide: enableFirstRunGuide,
      guideProgressStore: store,
    ),
  );
}

AppUser _user() {
  return const AppUser(
    id: 'user-1',
    fullName: 'Aisyah',
    email: 'aisyah@test.local',
    role: UserRole.admin,
    isActive: true,
  );
}

class _FakeAssessmentRepository implements AssessmentRepository {
  @override
  Future<Assessment> createAssessment(AssessmentDraft draft) async {
    throw UnimplementedError();
  }

  @override
  Future<void> correctAssessment({
    required String assessmentId,
    required String reason,
    required Map<String, dynamic> changes,
  }) async {}

  @override
  Future<void> deleteAssessment({
    required String assessmentId,
    required String reason,
  }) async {}

  @override
  Future<List<AcademicPeriod>> fetchAcademicPeriods() async => const [];

  @override
  Future<List<Assessment>> fetchAssessments(AssessmentQuery query) async {
    return const [];
  }

  @override
  Future<List<AssessmentRubric>> fetchActiveRubrics() async => const [];

  @override
  Future<List<AuditLogEntry>> fetchAuditLogs({
    String? assessmentId,
    int limit = 100,
  }) async => const [];

  @override
  Future<DashboardStats> fetchDashboardStats(AppUser user) async {
    return DashboardStats.empty;
  }

  @override
  Future<List<StudentOption>> fetchStudents() async => const [];

  @override
  Future<StudentProgressPosition?> fetchMyProgressPosition({
    DateTime? from,
    DateTime? to,
    AssessmentCategory? category,
  }) async => null;
}
