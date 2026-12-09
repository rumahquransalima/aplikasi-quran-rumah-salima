import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/progress_analytics.dart';

/// Perbandingan agregat nilai numerik antar cabang pada filter aktif.
class BranchComparisonCard extends StatelessWidget {
  const BranchComparisonCard({super.key, required this.summaries});

  final List<BranchSummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perbandingan Cabang',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Rata-rata nilai numerik per cabang pada filter ini.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            if (summaries.isEmpty)
              Text(
                'Belum ada data cabang pada filter ini.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final summary in summaries)
                Padding(
                  key: ValueKey('branch-summary-${summary.branchId}'),
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _BranchRow(summary: summary),
                ),
          ],
        ),
      ),
    );
  }
}

class _BranchRow extends StatelessWidget {
  const _BranchRow({required this.summary});

  final BranchSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final score = summary.averageScore;
    final rosterCount = summary.rosterCount;
    final coverage = summary.coverage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                summary.branchName,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              AppFormatters.score(score),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.emeraldDeep,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          label:
              'Cakupan ${summary.branchName} '
              '${summary.studentCount} dari ${rosterCount ?? summary.studentCount} santri',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (score ?? 0) / 100,
              minHeight: 6,
              backgroundColor: AppColors.outlineSoft,
              color: AppColors.emerald,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              '${summary.assessmentCount} penilaian',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Text(
              rosterCount == null
                  ? '${summary.studentCount} santri dinilai'
                  : '${summary.studentCount} dari $rosterCount santri',
              style: theme.textTheme.bodySmall?.copyWith(
                color: coverage == null
                    ? colorScheme.onSurfaceVariant
                    : null,
                fontWeight: coverage == null ? null : FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
