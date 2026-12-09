import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';
import 'package:rumah_quran_salima/features/assessment/data/assessment_repository.dart';
import 'package:rumah_quran_salima/features/auth/domain/app_user.dart';
import 'package:rumah_quran_salima/features/progress/presentation/progress_tab.dart';

import '../../../../integration_test/support/fake_backend.dart';

Future<AppUser> signedInUser(FakeBackend backend, String userId) async {
  backend.currentUserId = userId;
  return backend.currentAppUser!;
}

Widget progressApp(AppUser user, AssessmentRepository repository) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: ProgressTab(user: user, repository: repository)),
  );
}

/// Melebarkan viewport agar semua kartu terbangun dalam satu layar uji.
void useLargeProgressViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
