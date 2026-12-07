import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/islamic_pattern.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/domain/app_user.dart';
import '../data/guide_progress_store.dart';
import '../domain/guide_content.dart';
import '../domain/guide_models.dart';
import 'guide_chapter_screen.dart';

/// Daftar bab panduan lengkap sesuai role pengguna.
class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.user,
    required this.onOpenTab,
    this.progressStore,
  });

  final AppUser user;
  final ValueChanged<int> onOpenTab;
  final GuideProgressStore? progressStore;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  late final GuideProgressStore _store;
  late final List<GuideChapter> _chapters;
  Set<String> _completed = const {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _store = widget.progressStore ?? GuideProgressStore();
    _chapters = GuideContent.forRole(widget.user.role);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final completed = await _store.loadCompleted(widget.user.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _completed = completed;
      _isLoading = false;
    });
  }

  int get _completedCount =>
      _chapters.where((chapter) => _completed.contains(chapter.id)).length;

  GuideChapter? get _nextChapter {
    for (final chapter in _chapters) {
      if (!_completed.contains(chapter.id)) {
        return chapter;
      }
    }
    return null;
  }

  Future<void> _openChapter(GuideChapter chapter) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => GuideChapterScreen(
          user: widget.user,
          chapter: chapter,
          onOpenTab: widget.onOpenTab,
          progressStore: _store,
          initiallyCompleted: _completed.contains(chapter.id),
        ),
      ),
    );

    if (changed == true && mounted) {
      await _loadProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _chapters.isEmpty
        ? 0.0
        : _completedCount / _chapters.length;
    final nextChapter = _nextChapter;

    return Scaffold(
      appBar: AppBar(title: Text('Panduan ${widget.user.role.label}')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  _GuideHero(
                    roleLabel: widget.user.role.label,
                    completedCount: _completedCount,
                    totalCount: _chapters.length,
                    progress: progress,
                    nextChapter: nextChapter,
                    nextChapterNumber: nextChapter == null
                        ? null
                        : _chapters.indexOf(nextChapter) + 1,
                    onContinue: nextChapter == null
                        ? null
                        : () => _openChapter(nextChapter),
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(
                    title: 'Daftar Bab',
                    subtitle: 'Panduan lengkap dan berurutan.',
                    compact: true,
                  ),
                  const SizedBox(height: 12),
                  for (var index = 0; index < _chapters.length; index++)
                    _ChapterTile(
                      chapter: _chapters[index],
                      number: index + 1,
                      isCompleted: _completed.contains(_chapters[index].id),
                      isNext: nextChapter?.id == _chapters[index].id,
                      onTap: () => _openChapter(_chapters[index]),
                    ),
                ],
              ),
      ),
    );
  }
}

class _GuideHero extends StatelessWidget {
  const _GuideHero({
    required this.roleLabel,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
    required this.nextChapter,
    required this.nextChapterNumber,
    required this.onContinue,
  });

  final String roleLabel;
  final int completedCount;
  final int totalCount;
  final double progress;
  final GuideChapter? nextChapter;
  final int? nextChapterNumber;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.liftedShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IslamicPattern(
                color: AppColors.gold,
                opacity: 0.09,
                spacing: 50,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PANDUAN $roleLabel',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belajar aplikasi, langkah demi langkah.',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.cream,
                      fontSize: 22,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ikuti bab berurutan, lalu coba langsung di layar aslinya.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.75),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: AppColors.cream.withValues(alpha: 0.2),
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$completedCount dari $totalCount bab selesai',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.75),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onContinue,
                    icon: Icon(
                      nextChapter == null
                          ? Icons.check_circle_rounded
                          : Icons.play_arrow_rounded,
                      size: 19,
                    ),
                    label: Text(
                      nextChapter == null
                          ? 'Semua bab selesai'
                          : 'Lanjutkan Bab $nextChapterNumber',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.emeraldDeep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.chapter,
    required this.number,
    required this.isCompleted,
    required this.isNext,
    required this.onTap,
  });

  final GuideChapter chapter;
  final int number;
  final bool isCompleted;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isNext
            ? BorderSide(color: AppColors.gold.withValues(alpha: 0.8))
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppColors.emeraldMist
                : colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.emerald,
                  )
                : Text(
                    '$number',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        title: Text(
          chapter.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            chapter.goal,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
              fontSize: 11,
            ),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 20),
        onTap: onTap,
      ),
    );
  }
}
