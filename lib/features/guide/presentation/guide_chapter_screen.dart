import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/domain/app_user.dart';
import '../data/guide_progress_store.dart';
import '../domain/guide_content.dart';
import '../domain/guide_models.dart';
import 'guide_navigation.dart';

/// Isi satu bab panduan: tujuan, langkah bernomor, tips, dan aksi.
class GuideChapterScreen extends StatefulWidget {
  const GuideChapterScreen({
    super.key,
    required this.user,
    required this.chapter,
    required this.onOpenTab,
    this.progressStore,
    this.initiallyCompleted = false,
  });

  final AppUser user;
  final GuideChapter chapter;
  final ValueChanged<int> onOpenTab;
  final GuideProgressStore? progressStore;
  final bool initiallyCompleted;

  @override
  State<GuideChapterScreen> createState() => _GuideChapterScreenState();
}

class _GuideChapterScreenState extends State<GuideChapterScreen> {
  late final GuideProgressStore _store;
  late bool _isCompleted;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _store = widget.progressStore ?? GuideProgressStore();
    _isCompleted = widget.initiallyCompleted;
  }

  Future<void> _markCompleted() async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);

    final completed = await _store.loadCompleted(widget.user.id);
    completed.add(widget.chapter.id);
    await _store.saveCompleted(widget.user.id, completed);

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
      _isCompleted = true;
    });
    Navigator.of(context).pop(true);
  }

  Future<void> _openTarget() async {
    final target = widget.chapter.target;
    if (target == null) {
      return;
    }

    await openGuideTarget(
      context: context,
      user: widget.user,
      onOpenTab: widget.onOpenTab,
      target: target,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chapters = GuideContent.forRole(widget.user.role);
    final chapterIndex = chapters.indexWhere(
      (chapter) => chapter.id == widget.chapter.id,
    );
    final chapterNumber = chapterIndex < 0 ? 1 : chapterIndex + 1;

    return Scaffold(
      appBar: AppBar(title: Text('Bab $chapterNumber')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'BAB $chapterNumber DARI ${chapters.length}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.goldInk,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.chapter.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 14),
            _GoalCard(goal: widget.chapter.goal),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Langkah-langkah',
              subtitle: 'Ikuti berurutan agar tidak ada yang terlewat.',
              compact: true,
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < widget.chapter.steps.length; index++)
              _StepCard(number: index + 1, text: widget.chapter.steps[index]),
            if (widget.chapter.tip != null) ...[
              const SizedBox(height: 6),
              _TipCard(text: widget.chapter.tip!),
            ],
            if (widget.chapter.target != null) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: _openTarget,
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Coba sekarang'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  side: BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            onPressed: _isSaving
                ? null
                : _isCompleted
                ? () => Navigator.of(context).pop(false)
                : _markCompleted,
            icon: Icon(
              _isCompleted ? Icons.check_circle_rounded : Icons.check_rounded,
              size: 19,
            ),
            label: Text(
              _isSaving
                  ? 'Menyimpan...'
                  : _isCompleted
                  ? 'Selesai'
                  : 'Tandai Selesai',
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final String goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.flag_outlined,
            size: 20,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              goal,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.goldSoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            size: 20,
            color: AppColors.goldInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.goldInk,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
