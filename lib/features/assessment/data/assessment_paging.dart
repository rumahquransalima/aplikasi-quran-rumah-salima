import '../domain/assessment.dart';
import 'assessment_repository.dart';

/// Hasil pemuatan seluruh penilaian beserta penanda keterpotongan.
class AssessmentFetchResult {
  const AssessmentFetchResult({
    required this.assessments,
    required this.truncated,
  });

  final List<Assessment> assessments;

  /// `true` bila hasil berhenti di `maxRows` sebelum data habis.
  final bool truncated;
}

/// Membaca seluruh baris penilaian yang cocok dengan filter, bukan hanya satu
/// halaman. Dipakai untuk statistik, ranking, dan laporan yang harus lengkap.
extension AssessmentPaging on AssessmentRepository {
  Future<List<Assessment>> fetchAllAssessments(
    AssessmentQuery query, {
    int pageSize = 500,
    int maxRows = 20000,
  }) async {
    final result = await fetchAllAssessmentsResult(
      query,
      pageSize: pageSize,
      maxRows: maxRows,
    );
    return result.assessments;
  }

  /// Seperti [fetchAllAssessments], tetapi menandai bila data terpotong.
  Future<AssessmentFetchResult> fetchAllAssessmentsResult(
    AssessmentQuery query, {
    int pageSize = 500,
    int maxRows = 20000,
  }) async {
    final all = <Assessment>[];
    var offset = query.offset;
    var truncated = false;

    while (true) {
      final page = await fetchAssessments(
        query.copyWith(limit: pageSize, offset: offset),
      );

      final remaining = maxRows - all.length;
      if (page.length > remaining) {
        all.addAll(page.take(remaining));
        truncated = true;
        break;
      }

      all.addAll(page);

      if (page.length < pageSize) {
        break;
      }
      offset += page.length;

      if (all.length >= maxRows) {
        // Tepat di batas dengan halaman penuh: cek apakah masih ada data.
        final probe = await fetchAssessments(
          query.copyWith(limit: 1, offset: offset),
        );
        truncated = probe.isNotEmpty;
        break;
      }
    }

    return AssessmentFetchResult(assessments: all, truncated: truncated);
  }
}
