import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/progress_analytics.dart';

/// Daftar santri yang perlu ditindaklanjuti musyrifah.
class AttentionCard extends StatelessWidget {
  const AttentionCard({super.key, required this.entries, this.periodLabel});

  final List<StudentAttentionEntry> entries;
  final String? periodLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showBranch =
        entries.map((entry) => entry.branchName).toSet().length > 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perlu Perhatian',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              periodLabel == null
                  ? 'Santri yang perlu ditindaklanjuti pada filter ini.'
                  : 'Santri yang perlu ditindaklanjuti pada $periodLabel.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppColors.emerald,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Semua santri pada filter ini terpantau baik.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              )
            else
              for (final entry in entries)
                Padding(
                  key: ValueKey('attention-${entry.studentId}'),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AttentionRow(
                    entry: entry,
                    showBranch: showBranch,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.entry, required this.showBranch});

  final StudentAttentionEntry entry;
  final bool showBranch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final reason = _ReasonStyle.of(entry);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.emeraldMist,
          child: Text(
            _initials(entry.studentName),
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.emeraldDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      entry.studentName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (entry.averageScore != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      AppFormatters.score(entry.averageScore),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.emeraldDeep,
                      ),
                    ),
                  ],
                ],
              ),
              if (showBranch)
                Text(
                  entry.branchName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: reason.background,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(reason.icon, size: 14, color: reason.foreground),
                        const SizedBox(width: 4),
                        Text(
                          reason.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: reason.foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.assessmentCount > 0 &&
                      entry.reason != AttentionReason.notAssessed)
                    Text(
                      '${entry.assessmentCount} penilaian',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }
}

class _ReasonStyle {
  const _ReasonStyle({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  static _ReasonStyle of(StudentAttentionEntry entry) {
    switch (entry.reason) {
      case AttentionReason.declining:
        return _ReasonStyle(
          label:
              'Turun ${AppFormatters.score(entry.delta?.abs() ?? 0)} poin',
          icon: Icons.trending_down,
          background: AppColors.errorSoft,
          foreground: AppColors.error,
        );
      case AttentionReason.lowScore:
        return const _ReasonStyle(
          label: 'Nilai rendah',
          icon: Icons.warning_amber_rounded,
          background: AppColors.goldSoft,
          foreground: AppColors.goldInk,
        );
      case AttentionReason.notAssessed:
        return const _ReasonStyle(
          label: 'Belum dinilai',
          icon: Icons.pending_actions,
          background: AppColors.outlineSoft,
          foreground: AppColors.ink,
        );
      case AttentionReason.stale:
        return const _ReasonStyle(
          label: 'Lama tidak dinilai',
          icon: Icons.schedule,
          background: AppColors.outlineSoft,
          foreground: AppColors.ink,
        );
    }
  }
}
