import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:rumah_quran_salima/features/admin/data/admin_repository.dart';
import 'package:rumah_quran_salima/features/admin/domain/admin_models.dart';
import 'package:rumah_quran_salima/features/assessment/data/assessment_repository.dart';
import 'package:rumah_quran_salima/features/assessment/domain/academic_period.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment.dart';
import 'package:rumah_quran_salima/features/assessment/domain/assessment_rubric.dart';
import 'package:rumah_quran_salima/features/assessment/domain/audit_log_entry.dart';
import 'package:rumah_quran_salima/features/assessment/domain/dashboard_stats.dart';
import 'package:rumah_quran_salima/features/assessment/domain/student_option.dart';
import 'package:rumah_quran_salima/features/progress/domain/student_progress_position.dart';
import 'package:rumah_quran_salima/features/auth/data/auth_repository.dart';
import 'package:rumah_quran_salima/features/auth/domain/app_user.dart';
import 'package:rumah_quran_salima/features/auth/domain/auth_exception.dart';
import 'package:rumah_quran_salima/features/auth/domain/user_role.dart';

T? _firstOrNull<T>(Iterable<T> items) {
  for (final item in items) {
    return item;
  }
  return null;
}

/// Data in-memory untuk E2E tanpa Supabase.
///
/// Semua repository palsu berbagi satu [FakeBackend] agar perubahan dari satu
/// layar (mis. koreksi penilaian) langsung terlihat di layar lain.
class FakeBackend {
  FakeBackend() {
    branches.addAll(const [
      BranchInfo(id: 'b-a', name: 'Cabang A - Pusat'),
      BranchInfo(id: 'b-b', name: 'Cabang B - Timur'),
      BranchInfo(id: 'b-c', name: 'Cabang C - Barat'),
    ]);

    users.addAll([
      _user(
        id: 'u-admin',
        name: 'Admin Salima',
        email: 'admin@test.local',
        password: 'admin123',
        role: UserRole.admin,
        branches: branches,
      ),
      _user(
        id: 'u-musyrifah',
        name: 'Ustadzah Fatimah',
        email: 'musyrifah@test.local',
        password: 'musyrifah123',
        role: UserRole.musyrifah,
        branches: [branches[0], branches[2]],
      ),
      _user(
        id: 'u-santri',
        name: 'Aisyah Nur Fadhilah',
        email: 'santri@test.local',
        password: 'santri123',
        role: UserRole.mahasantri,
        branches: [branches[0]],
        studentId: 's-1',
        studentNis: 'A-001',
      ),
    ]);

    students.addAll(const [
      AdminStudent(
        id: 's-1',
        fullName: 'Aisyah Nur Fadhilah',
        nis: 'A-001',
        branchId: 'b-a',
        branchName: 'Cabang A - Pusat',
        isActive: true,
        userId: 'u-santri',
      ),
      AdminStudent(
        id: 's-2',
        fullName: 'Muhammad Fathan',
        nis: 'A-002',
        branchId: 'b-a',
        branchName: 'Cabang A - Pusat',
        isActive: true,
      ),
      AdminStudent(
        id: 's-3',
        fullName: 'Khadijah Az-Zahra',
        nis: 'B-001',
        branchId: 'b-b',
        branchName: 'Cabang B - Timur',
        isActive: true,
      ),
    ]);

    periods.add(
      AcademicPeriod(
        id: 'p-1',
        name: 'Semester Ganjil 2026/2027',
        periodType: 'semester',
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 12, 31),
        isDefault: true,
      ),
    );

    for (final category in AssessmentCategory.values) {
      for (final predicate in Predicate.values) {
        rubrics.add(
          AssessmentRubric(
            id: 'r-${category.value}-${predicate.name}',
            category: category,
            predicate: predicate,
            description:
                '${category.label} ${predicate.label}: '
                'bacaan lancar dan tartil sesuai target.',
            minScore: switch (predicate) {
              Predicate.mumtaz => 90,
              Predicate.jayyidJiddan => 80,
              Predicate.jayyid => 70,
              Predicate.mengulang => 0,
            },
            maxScore: switch (predicate) {
              Predicate.mumtaz => 100,
              Predicate.jayyidJiddan => 89,
              Predicate.jayyid => 79,
              Predicate.mengulang => 69,
            },
            isActive: true,
          ),
        );
      }
    }

    final now = DateTime(2026, 11, 25);
    assessments.addAll([
      _assessment(
        id: 'a-1',
        student: students[0],
        category: AssessmentCategory.ziyadah,
        date: now,
        predicate: Predicate.mumtaz,
        score: 95,
        juz: ('1a', '1b'),
        notes: 'Setoran baru lancar.',
      ),
      _assessment(
        id: 'a-2',
        student: students[0],
        category: AssessmentCategory.murojaah,
        date: now.subtract(const Duration(days: 2)),
        predicate: Predicate.jayyidJiddan,
        score: 85,
        juz: ('1a', '1a'),
        notes: 'Murojaah stabil.',
      ),
      _assessment(
        id: 'a-3',
        student: students[0],
        category: AssessmentCategory.tahsin,
        date: now.subtract(const Duration(days: 4)),
        predicate: Predicate.jayyid,
        score: 76,
        juz: ('1b', '1b'),
        notes: 'Perbaikan makhraj huruf tebal.',
      ),
      _assessment(
        id: 'a-4',
        student: students[1],
        category: AssessmentCategory.tashih,
        date: now.subtract(const Duration(days: 1)),
        predicate: Predicate.mumtaz,
        score: 92,
        juz: ('2a', '2a'),
        notes: 'Tashih lancar.',
      ),
      _assessment(
        id: 'a-5',
        student: students[2],
        category: AssessmentCategory.tasmi,
        date: now.subtract(const Duration(days: 3)),
        predicate: Predicate.jayyidJiddan,
        score: 84,
        juz: ('3a', '3b'),
        notes: 'Simaan juz 3.',
      ),
      _assessment(
        id: 'a-6',
        student: students[0],
        category: AssessmentCategory.juziah,
        date: now.subtract(const Duration(days: 7)),
        predicate: Predicate.jayyid,
        score: 78,
        juz: ('1a', '1b'),
        notes: 'Penilaian per juz.',
      ),
    ]);

    auditLogs.add(
      AuditLogEntry(
        id: 'log-1',
        assessmentId: 'a-2',
        action: 'UPDATE',
        changedByName: 'Ustadzah Fatimah',
        correctionReason: 'Predikat dinaikkan setelah evaluasi ulang.',
        oldData: const {'predicate': 'Jayyid'},
        newData: const {'predicate': 'Jayyid Jiddan'},
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    );

    assignments.addAll(const [
      StaffAssignment(
        id: 'sa-1',
        userId: 'u-musyrifah',
        userName: 'Ustadzah Fatimah',
        branchId: 'b-a',
        branchName: 'Cabang A - Pusat',
      ),
      StaffAssignment(
        id: 'sa-2',
        userId: 'u-musyrifah',
        userName: 'Ustadzah Fatimah',
        branchId: 'b-c',
        branchName: 'Cabang C - Barat',
      ),
    ]);
  }

  final branches = <BranchInfo>[];
  final students = <AdminStudent>[];
  final users = <FakeUser>[];
  final assessments = <Assessment>[];
  final periods = <AcademicPeriod>[];
  final rubrics = <AssessmentRubric>[];
  final auditLogs = <AuditLogEntry>[];
  final assignments = <StaffAssignment>[];

  String? currentUserId;
  int _sequence = 100;

  String nextId(String prefix) => '$prefix-${_sequence++}';

  FakeUser? get currentUser =>
      _firstOrNull(users.where((user) => user.id == currentUserId));

  AppUser? get currentAppUser => currentUser?.toAppUser();

  FakeUser _user({
    required String id,
    required String name,
    required String email,
    required String password,
    required UserRole role,
    required List<BranchInfo> branches,
    String? studentId,
    String? studentNis,
  }) {
    return FakeUser(
      id: id,
      fullName: name,
      email: email,
      password: password,
      role: role,
      branches: List.of(branches),
      studentId: studentId,
      studentNis: studentNis,
    );
  }

  Assessment _assessment({
    required String id,
    required AdminStudent student,
    required AssessmentCategory category,
    required DateTime date,
    required Predicate predicate,
    required double score,
    required (String, String) juz,
    required String notes,
  }) {
    return Assessment(
      id: id,
      studentId: student.id,
      studentName: student.fullName,
      studentNis: student.nis,
      branchId: student.branchId,
      branchName: student.branchName,
      evaluatorId: 'u-musyrifah',
      evaluatorName: 'Ustadzah Fatimah',
      category: category,
      assessmentDate: date,
      juzStart: juz.$1,
      juzEnd: juz.$2,
      predicate: predicate,
      numericScore: score,
      notes: notes,
      createdAt: date,
    );
  }
}

class FakeUser {
  FakeUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
    required this.branches,
    this.studentId,
    this.studentNis,
    this.phone,
  });

  final String id;
  String fullName;
  final String email;
  final String password;
  final UserRole role;
  final List<BranchInfo> branches;
  final String? studentId;
  final String? studentNis;
  String? phone;

  AppUser toAppUser() {
    return AppUser(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      role: role,
      isActive: true,
      branches: branches,
      studentId: studentId,
      studentNis: studentNis,
    );
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.backend);

  final FakeBackend backend;
  final _authState = StreamController<supabase.AuthState>.broadcast();

  @override
  supabase.Session? get currentSession => null;

  @override
  String? get currentUserId => backend.currentUserId;

  @override
  Stream<supabase.AuthState> get authStateChanges => _authState.stream;

  @override
  Future<AppUser?> fetchCurrentUser() async => backend.currentAppUser;

  @override
  Future<void> signIn({required String email, required String password}) async {
    final normalized = email.trim().toLowerCase();
    final user = _firstOrNull(
      backend.users.where((item) => item.email == normalized),
    );

    if (user == null || user.password != password) {
      throw const AuthRepositoryException('Email atau kata sandi salah.');
    }

    backend.currentUserId = user.id;
    _authState.add(
      const supabase.AuthState(supabase.AuthChangeEvent.signedIn, null),
    );
  }

  @override
  Future<void> signOut() async {
    backend.currentUserId = null;
    _authState.add(
      const supabase.AuthState(supabase.AuthChangeEvent.signedOut, null),
    );
  }

  @override
  Future<SignUpResult> signUp({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (backend.users.any((item) => item.email == normalized)) {
      throw const AuthRepositoryException('Email sudah terdaftar.');
    }

    final user = FakeUser(
      id: backend.nextId('u'),
      fullName: fullName,
      email: normalized,
      password: password,
      role: UserRole.mahasantri,
      branches: const [],
      phone: phone,
    );
    backend.users.add(user);
    backend.currentUserId = user.id;
    _authState.add(
      const supabase.AuthState(supabase.AuthChangeEvent.signedIn, null),
    );
    return const SignUpResult(requiresEmailConfirmation: false);
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> updatePassword(String password) async {}

  @override
  Future<void> updateProfile({required String fullName, String? phone}) async {
    final user = backend.currentUser;
    if (user == null) {
      throw const AuthRepositoryException('Sesi tidak ditemukan.');
    }
    user.fullName = fullName;
    user.phone = phone;
  }
}

class FakeAssessmentRepository implements AssessmentRepository {
  FakeAssessmentRepository(this.backend);

  final FakeBackend backend;

  AppUser? get _user => backend.currentAppUser;

  bool _canSee(Assessment assessment) {
    final user = _user;
    if (user == null) {
      return false;
    }
    if (user.isAdmin) {
      return true;
    }
    if (user.isMusyrifah) {
      return user.branches.any((branch) => branch.id == assessment.branchId);
    }
    return assessment.studentId == user.studentId;
  }

  @override
  Future<List<Assessment>> fetchAssessments(AssessmentQuery query) async {
    var result = backend.assessments.where(_canSee).toList();

    if (query.studentId != null) {
      result = result
          .where((item) => item.studentId == query.studentId)
          .toList();
    }
    if (query.branchId != null) {
      result = result.where((item) => item.branchId == query.branchId).toList();
    }
    if (query.category != null) {
      result = result.where((item) => item.category == query.category).toList();
    }
    if (query.from != null) {
      result = result
          .where((item) => !item.assessmentDate.isBefore(query.from!))
          .toList();
    }
    if (query.to != null) {
      result = result
          .where(
            (item) => !item.assessmentDate.isAfter(
              query.to!.add(const Duration(days: 1)),
            ),
          )
          .toList();
    }
    if (query.search != null && query.search!.trim().isNotEmpty) {
      final needle = query.search!.toLowerCase();
      result = result
          .where(
            (item) =>
                item.studentName.toLowerCase().contains(needle) ||
                (item.studentNis ?? '').toLowerCase().contains(needle),
          )
          .toList();
    }

    result.sort((a, b) => b.assessmentDate.compareTo(a.assessmentDate));
    final start = query.offset.clamp(0, result.length).toInt();
    final end = (start + query.limit).clamp(0, result.length).toInt();
    return result.sublist(start, end);
  }

  @override
  Future<Assessment> createAssessment(AssessmentDraft draft) async {
    final student = backend.students.firstWhere(
      (item) => item.id == draft.studentId,
    );
    final user = _user;
    if (user == null) {
      throw const AssessmentRepositoryException('Sesi tidak ditemukan.');
    }
    final now = DateTime.now();
    final assessment = Assessment(
      id: backend.nextId('a'),
      studentId: student.id,
      studentName: student.fullName,
      studentNis: student.nis,
      branchId: student.branchId,
      branchName: student.branchName,
      evaluatorId: user.id,
      evaluatorName: user.fullName,
      category: draft.category,
      assessmentDate: draft.assessmentDate,
      juzStart: draft.juzStart,
      juzEnd: draft.juzEnd,
      predicate: draft.predicate,
      numericScore: draft.numericScore,
      notes: draft.notes,
      createdAt: now,
    );
    backend.assessments.add(assessment);
    return assessment;
  }

  @override
  Future<void> correctAssessment({
    required String assessmentId,
    required String reason,
    required Map<String, dynamic> changes,
  }) async {
    final index = backend.assessments.indexWhere(
      (item) => item.id == assessmentId,
    );
    if (index < 0) {
      throw const AssessmentRepositoryException('Penilaian tidak ditemukan.');
    }
    final old = backend.assessments[index];
    final user = _user;
    backend.assessments[index] = Assessment(
      id: old.id,
      studentId: old.studentId,
      studentName: old.studentName,
      studentNis: old.studentNis,
      branchId: old.branchId,
      branchName: old.branchName,
      evaluatorId: old.evaluatorId,
      evaluatorName: old.evaluatorName,
      category: AssessmentCategory.fromValue(
        changes['category'] as String? ?? old.category.value,
      ),
      assessmentDate:
          DateTime.tryParse(changes['assessment_date'] as String? ?? '') ??
          old.assessmentDate,
      juzStart: changes['juz_start'] as String? ?? old.juzStart,
      juzEnd: changes['juz_end'] as String? ?? old.juzEnd,
      predicate:
          Predicate.tryParse(changes['predicate'] as String?) ?? old.predicate,
      numericScore:
          (changes['numeric_score'] as num?)?.toDouble() ?? old.numericScore,
      notes: changes['notes'] as String? ?? old.notes,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    backend.auditLogs.insert(
      0,
      AuditLogEntry(
        id: backend.nextId('log'),
        assessmentId: old.id,
        action: 'UPDATE',
        changedByName: user?.fullName ?? 'Pengguna',
        correctionReason: reason,
        oldData: old.toCorrectionPayload(),
        newData: changes,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> deleteAssessment({
    required String assessmentId,
    required String reason,
  }) async {
    final user = _user;
    if (user == null || !user.isAdmin) {
      throw const AssessmentRepositoryException(
        'Hanya admin yang dapat menghapus penilaian.',
      );
    }
    final index = backend.assessments.indexWhere(
      (item) => item.id == assessmentId,
    );
    if (index < 0) {
      throw const AssessmentRepositoryException('Penilaian tidak ditemukan.');
    }
    final old = backend.assessments.removeAt(index);
    backend.auditLogs.insert(
      0,
      AuditLogEntry(
        id: backend.nextId('log'),
        assessmentId: old.id,
        action: 'DELETE',
        changedByName: user.fullName,
        correctionReason: reason,
        oldData: old.toCorrectionPayload(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<StudentOption>> fetchStudents() async {
    final user = _user;
    if (user == null) {
      return const [];
    }

    final visible = backend.students.where((student) {
      if (user.isAdmin) {
        return student.isActive;
      }
      if (user.isMusyrifah) {
        return student.isActive &&
            user.branches.any((branch) => branch.id == student.branchId);
      }
      return student.id == user.studentId;
    });

    return visible
        .map(
          (student) => StudentOption(
            id: student.id,
            fullName: student.fullName,
            nis: student.nis,
            branchId: student.branchId,
            branchName: student.branchName,
            isActive: student.isActive,
          ),
        )
        .toList();
  }

  @override
  Future<StudentProgressPosition?> fetchMyProgressPosition({
    DateTime? from,
    DateTime? to,
    AssessmentCategory? category,
  }) async {
    final studentId = _user?.studentId;
    if (studentId == null) {
      return null;
    }
    final me = _firstOrNull(
      backend.students.where((student) => student.id == studentId),
    );
    if (me == null) {
      return null;
    }

    bool inRange(DateTime date) {
      final day = DateTime(date.year, date.month, date.day);
      if (from != null &&
          day.isBefore(DateTime(from.year, from.month, from.day))) {
        return false;
      }
      if (to != null && day.isAfter(DateTime(to.year, to.month, to.day))) {
        return false;
      }
      return true;
    }

    final averages = <String, double>{};
    final peers = backend.students.where(
      (student) => student.isActive && student.branchId == me.branchId,
    );
    for (final peer in peers) {
      final scores = backend.assessments
          .where(
            (assessment) =>
                assessment.studentId == peer.id &&
                assessment.numericScore != null &&
                inRange(assessment.assessmentDate) &&
                (category == null || assessment.category == category),
          )
          .map((assessment) => assessment.numericScore!)
          .toList();
      if (scores.isEmpty) {
        continue;
      }
      averages[peer.id] = scores.reduce((a, b) => a + b) / scores.length;
    }

    final myAverage = averages[studentId];
    if (myAverage == null) {
      return null;
    }

    final higher = averages.values.where((value) => value > myAverage).length;
    final cohortAverage =
        averages.values.reduce((a, b) => a + b) / averages.length;

    return StudentProgressPosition(
      position: higher + 1,
      totalStudents: averages.length,
      averageScore: myAverage,
      cohortAverage: cohortAverage,
    );
  }

  @override
  Future<List<AcademicPeriod>> fetchAcademicPeriods() async {
    return List.of(backend.periods);
  }

  @override
  Future<List<AssessmentRubric>> fetchActiveRubrics() async {
    return backend.rubrics.where((rubric) => rubric.isActive).toList();
  }

  @override
  Future<List<AuditLogEntry>> fetchAuditLogs({
    String? assessmentId,
    int limit = 100,
  }) async {
    final user = _user;
    if (user == null || !user.isAdmin) {
      return const [];
    }
    final logs = backend.auditLogs
        .where(
          (log) => assessmentId == null || log.assessmentId == assessmentId,
        )
        .take(limit)
        .toList();
    return logs;
  }

  @override
  Future<DashboardStats> fetchDashboardStats(AppUser user) async {
    final visible = backend.assessments.where(_canSee).toList();
    final visibleStudents = await fetchStudents();

    final predicateCounts = <Predicate, int>{};
    for (final assessment in visible) {
      if (assessment.predicate != null) {
        predicateCounts.update(
          assessment.predicate!,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }

    final scored = visible
        .where((assessment) => assessment.numericScore != null)
        .toList();
    final average = scored.isEmpty
        ? null
        : scored
                  .map((assessment) => assessment.numericScore!)
                  .reduce((a, b) => a + b) /
              scored.length;

    final now = DateTime.now();
    final thisMonthRows = visible
        .where(
          (assessment) =>
              assessment.assessmentDate.year == now.year &&
              assessment.assessmentDate.month == now.month,
        )
        .toList();
    final thisMonth = thisMonthRows.length;
    final thisMonthScored = thisMonthRows
        .where((assessment) => assessment.numericScore != null)
        .toList();

    final branchStats = <BranchStat>[];
    for (final branch in backend.branches) {
      final branchStudents = visibleStudents
          .where((student) => student.branchId == branch.id)
          .length;
      final branchAssessments = visible
          .where((assessment) => assessment.branchId == branch.id)
          .toList();
      if (branchStudents == 0 && branchAssessments.isEmpty) {
        continue;
      }
      final branchScored = branchAssessments
          .where((assessment) => assessment.numericScore != null)
          .toList();
      branchStats.add(
        BranchStat(
          branchId: branch.id,
          branchName: branch.name,
          studentCount: branchStudents,
          assessmentCount: branchAssessments.length,
          averageScore: branchScored.isEmpty
              ? null
              : branchScored
                        .map((assessment) => assessment.numericScore!)
                        .reduce((a, b) => a + b) /
                    branchScored.length,
        ),
      );
    }

    visible.sort((a, b) => b.assessmentDate.compareTo(a.assessmentDate));

    return DashboardStats(
      totalStudents: visibleStudents.length,
      totalAssessments: visible.length,
      assessmentsThisMonth: thisMonth,
      averageScore: average,
      averageScoreThisMonth: thisMonthScored.isEmpty
          ? null
          : thisMonthScored
                    .map((assessment) => assessment.numericScore!)
                    .reduce((a, b) => a + b) /
                thisMonthScored.length,
      numericScoreCount: scored.length,
      predicateCounts: predicateCounts,
      recentAssessments: visible.take(5).toList(),
      branchStats: branchStats,
    );
  }
}

class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository(this.backend);

  final FakeBackend backend;

  @override
  Future<List<BranchInfo>> fetchBranches() async => List.of(backend.branches);

  @override
  Future<void> createBranch(String name) async {
    backend.branches.add(BranchInfo(id: backend.nextId('b'), name: name));
  }

  @override
  Future<void> updateBranch({
    required String id,
    required String name,
    required bool isActive,
  }) async {
    final index = backend.branches.indexWhere((item) => item.id == id);
    if (index >= 0) {
      backend.branches[index] = BranchInfo(
        id: id,
        name: name,
        isActive: isActive,
      );
    }
  }

  @override
  Future<List<AdminStudent>> fetchStudents() async => List.of(backend.students);

  @override
  Future<void> createStudent({
    required String fullName,
    String? nis,
    required String branchId,
    String? userId,
  }) async {
    final branch = backend.branches.firstWhere((item) => item.id == branchId);
    backend.students.add(
      AdminStudent(
        id: backend.nextId('s'),
        fullName: fullName,
        nis: nis,
        branchId: branchId,
        branchName: branch.name,
        isActive: true,
        userId: userId,
      ),
    );
  }

  @override
  Future<void> updateStudent({
    required String id,
    required String fullName,
    String? nis,
    required String branchId,
    required bool isActive,
    String? userId,
  }) async {
    final index = backend.students.indexWhere((item) => item.id == id);
    if (index < 0) {
      return;
    }
    final branch = backend.branches.firstWhere((item) => item.id == branchId);
    backend.students[index] = AdminStudent(
      id: id,
      fullName: fullName,
      nis: nis,
      branchId: branchId,
      branchName: branch.name,
      isActive: isActive,
      userId: userId,
    );
  }

  @override
  Future<List<AdminProfile>> fetchProfiles() async {
    return backend.users
        .map(
          (user) => AdminProfile(
            id: user.id,
            fullName: user.fullName,
            email: user.email,
            role: user.role,
            isActive: true,
          ),
        )
        .toList();
  }

  @override
  Future<void> updateUser({
    required String id,
    required UserRole role,
    required bool isActive,
  }) async {}

  @override
  Future<List<StaffAssignment>> fetchAssignments() async =>
      List.of(backend.assignments);

  @override
  Future<void> assignStaff({
    required String userId,
    required String branchId,
  }) async {
    final user = backend.users.firstWhere((item) => item.id == userId);
    final branch = backend.branches.firstWhere((item) => item.id == branchId);
    if (backend.assignments.any(
      (item) => item.userId == userId && item.branchId == branchId,
    )) {
      return;
    }
    backend.assignments.add(
      StaffAssignment(
        id: backend.nextId('sa'),
        userId: userId,
        userName: user.fullName,
        branchId: branchId,
        branchName: branch.name,
      ),
    );
  }

  @override
  Future<void> removeAssignment(String id) async {
    backend.assignments.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<AcademicPeriod>> fetchPeriods() async => List.of(backend.periods);

  @override
  Future<void> createPeriod({
    required String name,
    required String periodType,
    required DateTime startDate,
    required DateTime endDate,
    required bool isDefault,
  }) async {
    if (isDefault) {
      for (var i = 0; i < backend.periods.length; i++) {
        final period = backend.periods[i];
        backend.periods[i] = AcademicPeriod(
          id: period.id,
          name: period.name,
          periodType: period.periodType,
          startDate: period.startDate,
          endDate: period.endDate,
          isDefault: false,
        );
      }
    }
    backend.periods.add(
      AcademicPeriod(
        id: backend.nextId('p'),
        name: name,
        periodType: periodType,
        startDate: startDate,
        endDate: endDate,
        isDefault: isDefault,
      ),
    );
  }

  @override
  Future<void> updatePeriod({
    required String id,
    required String name,
    required String periodType,
    required DateTime startDate,
    required DateTime endDate,
    required bool isDefault,
  }) async {
    final index = backend.periods.indexWhere((item) => item.id == id);
    if (index >= 0) {
      backend.periods[index] = AcademicPeriod(
        id: id,
        name: name,
        periodType: periodType,
        startDate: startDate,
        endDate: endDate,
        isDefault: isDefault,
      );
    }
  }

  @override
  Future<void> deletePeriod(String id) async {
    backend.periods.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<AssessmentRubric>> fetchRubrics() async =>
      List.of(backend.rubrics);

  @override
  Future<void> saveRubric({
    String? id,
    required AssessmentCategory category,
    required Predicate predicate,
    required String description,
    double? minScore,
    double? maxScore,
    required bool isActive,
  }) async {
    final index = id == null
        ? -1
        : backend.rubrics.indexWhere((item) => item.id == id);
    final rubric = AssessmentRubric(
      id: id ?? backend.nextId('r'),
      category: category,
      predicate: predicate,
      description: description,
      minScore: minScore,
      maxScore: maxScore,
      isActive: isActive,
    );
    if (index >= 0) {
      backend.rubrics[index] = rubric;
    } else {
      backend.rubrics.add(rubric);
    }
  }

  @override
  Future<void> deleteRubric(String id) async {
    backend.rubrics.removeWhere((item) => item.id == id);
  }
}
