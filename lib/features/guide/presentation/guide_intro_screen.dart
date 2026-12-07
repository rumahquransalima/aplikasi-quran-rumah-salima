import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/islamic_pattern.dart';
import '../../auth/domain/app_user.dart';
import '../data/guide_progress_store.dart';
import '../domain/guide_content.dart';
import 'guide_screen.dart';

/// Layar sambutan panduan yang muncul sekali setelah login pertama.
class GuideIntroScreen extends StatefulWidget {
  const GuideIntroScreen({
    super.key,
    required this.user,
    required this.onOpenTab,
    this.progressStore,
  });

  final AppUser user;
  final ValueChanged<int> onOpenTab;
  final GuideProgressStore? progressStore;

  @override
  State<GuideIntroScreen> createState() => _GuideIntroScreenState();
}

class _GuideIntroScreenState extends State<GuideIntroScreen> {
  late final GuideProgressStore _store;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _store = widget.progressStore ?? GuideProgressStore();
  }

  Future<void> _start() async {
    if (_isClosing) {
      return;
    }
    setState(() => _isClosing = true);
    await _store.markIntroSeen(widget.user.id);

    if (!mounted) {
      return;
    }

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GuideScreen(
          user: widget.user,
          onOpenTab: widget.onOpenTab,
          progressStore: _store,
        ),
      ),
    );
  }

  Future<void> _skip() async {
    if (_isClosing) {
      return;
    }
    setState(() => _isClosing = true);
    await _store.markIntroSeen(widget.user.id);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chapters = GuideContent.forRole(widget.user.role);
    final preview = chapters.take(3).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isClosing ? null : _skip,
                child: const Text('Lewati'),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(26),
                boxShadow: AppColors.liftedShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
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
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.cream.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.gold,
                              size: 27,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Selamat datang, ${widget.user.fullName}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: AppColors.cream,
                              fontSize: 23,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Panduan ${widget.user.role.label} ini berisi '
                            '${chapters.length} bab berurutan. Ikuti dari awal '
                            'agar semua fitur terasa mudah.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.cream.withValues(alpha: 0.78),
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'YANG AKAN ANDA PELAJARI',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.goldInk,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 10),
            for (var index = 0; index < preview.length; index++)
              _PreviewRow(
                number: index + 1,
                title: preview[index].title,
                isLast: index == preview.length - 1,
              ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.bookmark_outline_rounded,
                    size: 20,
                    color: colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Progres Anda tersimpan otomatis. Panduan bisa dibuka '
                      'lagi kapan saja dari Profil → Panduan Penggunaan.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isClosing ? null : _start,
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: Text(_isClosing ? 'Menyiapkan...' : 'Mulai dari Bab 1'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isClosing ? null : _skip,
              child: const Text('Nanti saja, lanjut ke aplikasi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    required this.number,
    required this.title,
    required this.isLast,
  });

  final int number;
  final String title;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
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
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
