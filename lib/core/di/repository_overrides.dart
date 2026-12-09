import 'package:flutter/foundation.dart';

import '../../features/admin/data/admin_repository.dart';
import '../../features/assessment/data/assessment_repository.dart';

/// Titik injeksi repository untuk E2E/integration test dengan backend palsu.
///
/// Di produksi nilainya `null`, sehingga layar tetap memakai implementasi
/// Supabase. Test mengisi nilai ini sekali di awal dan meresetnya di akhir.
abstract final class RepositoryOverrides {
  static AssessmentRepository? assessment;
  static AdminRepository? admin;

  @visibleForTesting
  static void reset() {
    assessment = null;
    admin = null;
  }
}
