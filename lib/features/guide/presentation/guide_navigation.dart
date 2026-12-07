import 'package:flutter/material.dart';

import '../../admin/presentation/admin_assignments_screen.dart';
import '../../admin/presentation/admin_branches_screen.dart';
import '../../admin/presentation/admin_hub_screen.dart';
import '../../admin/presentation/admin_periods_screen.dart';
import '../../admin/presentation/admin_rubrics_screen.dart';
import '../../admin/presentation/admin_students_screen.dart';
import '../../admin/presentation/admin_users_screen.dart';
import '../../assessment/domain/assessment.dart';
import '../../assessment/presentation/assessment_form_screen.dart';
import '../../auth/domain/app_user.dart';
import '../../history/presentation/audit_log_screen.dart';
import '../../report/presentation/report_screen.dart';
import '../domain/guide_models.dart';

/// Membuka layar asli yang dirujuk oleh sebuah bab panduan.
Future<void> openGuideTarget({
  required BuildContext context,
  required AppUser user,
  required ValueChanged<int> onOpenTab,
  required GuideTarget target,
}) async {
  switch (target) {
    case GuideTarget.homeTab:
      _openTab(context, onOpenTab, 0);
    case GuideTarget.progressTab:
      _openTab(context, onOpenTab, 1);
    case GuideTarget.historyTab:
      _openTab(context, onOpenTab, 2);
    case GuideTarget.profileTab:
      _openTab(context, onOpenTab, 3);
    case GuideTarget.assessmentFormZiyadah:
      await _pushAssessmentForm(context, user, AssessmentCategory.ziyadah);
    case GuideTarget.assessmentFormMurojaah:
      await _pushAssessmentForm(context, user, AssessmentCategory.murojaah);
    case GuideTarget.assessmentFormTahsin:
      await _pushAssessmentForm(context, user, AssessmentCategory.tahsin);
    case GuideTarget.assessmentFormTashih:
      await _pushAssessmentForm(context, user, AssessmentCategory.tashih);
    case GuideTarget.assessmentFormTasmi:
      await _pushAssessmentForm(context, user, AssessmentCategory.tasmi);
    case GuideTarget.assessmentFormJuziah:
      await _pushAssessmentForm(context, user, AssessmentCategory.juziah);
    case GuideTarget.report:
      await _push(context, ReportScreen(user: user));
    case GuideTarget.adminHub:
      await _push(context, AdminHubScreen(user: user));
    case GuideTarget.adminBranches:
      await _push(context, const AdminBranchesScreen());
    case GuideTarget.adminStudents:
      await _push(context, const AdminStudentsScreen());
    case GuideTarget.adminUsers:
      await _push(context, AdminUsersScreen(currentUserId: user.id));
    case GuideTarget.adminAssignments:
      await _push(context, const AdminAssignmentsScreen());
    case GuideTarget.adminPeriods:
      await _push(context, const AdminPeriodsScreen());
    case GuideTarget.adminRubrics:
      await _push(context, const AdminRubricsScreen());
    case GuideTarget.auditLog:
      await _push(context, const AuditLogScreen());
  }
}

void _openTab(BuildContext context, ValueChanged<int> onOpenTab, int index) {
  Navigator.of(context).popUntil((route) => route.isFirst);
  onOpenTab(index);
}

Future<void> _push(BuildContext context, Widget screen) {
  return Navigator.of(
    context,
  ).push<void>(MaterialPageRoute<void>(builder: (_) => screen));
}

Future<void> _pushAssessmentForm(
  BuildContext context,
  AppUser user,
  AssessmentCategory category,
) {
  return _push(context, AssessmentFormScreen(user: user, category: category));
}
