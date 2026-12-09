import 'package:flutter/material.dart';

import '../../../core/pwa/pwa_install.dart';
import '../../../core/pwa/pwa_install_banner.dart';
import '../../../core/pwa/pwa_install_prompt_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../auth/domain/app_user.dart';
import '../../guide/data/guide_progress_store.dart';
import '../../guide/presentation/guide_intro_screen.dart';
import '../../history/presentation/history_tab.dart';
import '../../profile/presentation/profile_tab.dart';
import '../../progress/presentation/progress_tab.dart';
import 'home_tab.dart';

/// Shell utama setelah login dengan empat tab sesuai technical guidelines.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.user,
    this.enableFirstRunGuide = true,
    this.guideProgressStore,
  });

  final AppUser user;

  /// Menampilkan panduan sambutan sekali setelah login pertama.
  final bool enableFirstRunGuide;

  /// Dapat diinjeksi pada widget test.
  final GuideProgressStore? guideProgressStore;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tabFadeController;
  late final Animation<double> _tabFade;
  late final PwaInstallPromptStore _pwaPromptStore;
  int _selectedIndex = 0;
  bool _showPwaBanner = false;
  bool _isInstallingPwa = false;

  @override
  void initState() {
    super.initState();
    _tabFadeController = AnimationController(
      vsync: this,
      duration: AppMotion.base,
      value: 1,
    );
    _tabFade = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(parent: _tabFadeController, curve: AppMotion.standard),
    );
    _pwaPromptStore = PwaInstallPromptStore();

    WidgetsBinding.instance.addPostFrameCallback((_) => _runShellHints());
  }

  /// Menampilkan panduan sambutan lebih dulu, lalu saran pemasangan PWA.
  Future<void> _runShellHints() async {
    if (widget.enableFirstRunGuide) {
      await _maybeShowGuideIntro();
    }
    if (!mounted || !PwaInstall.isSupported) {
      return;
    }

    if (widget.enableFirstRunGuide) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) {
        return;
      }
    }

    // Event beforeinstallprompt kadang baru tersedia setelah aplikasi siap.
    for (var attempt = 0; attempt < 3; attempt++) {
      if (PwaInstall.canPrompt || PwaInstall.isIosSafari) {
        break;
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) {
        return;
      }
    }

    await _maybeShowPwaBanner();
  }

  Future<void> _maybeShowPwaBanner() async {
    if (!mounted || PwaInstall.isStandalone) {
      return;
    }
    if (!PwaInstall.canPrompt && !PwaInstall.isIosSafari) {
      return;
    }

    final shouldShow = await _pwaPromptStore.shouldPrompt();
    if (!mounted || !shouldShow) {
      return;
    }
    setState(() => _showPwaBanner = true);
  }

  void _dismissPwaBanner() {
    setState(() => _showPwaBanner = false);
    _pwaPromptStore.snooze();
  }

  Future<void> _installPwa() async {
    if (_isInstallingPwa) {
      return;
    }

    if (PwaInstall.isIosSafari) {
      await _showIosInstallInstructions();
      await _pwaPromptStore.snooze(duration: const Duration(days: 14));
      if (mounted) {
        setState(() => _showPwaBanner = false);
      }
      return;
    }

    setState(() => _isInstallingPwa = true);
    final result = await PwaInstall.prompt();
    if (!mounted) {
      return;
    }
    setState(() => _isInstallingPwa = false);

    if (result == PwaInstallResult.accepted) {
      await _pwaPromptStore.markInstalled();
      if (mounted) {
        setState(() => _showPwaBanner = false);
      }
      return;
    }

    if (result == PwaInstallResult.dismissed) {
      await _pwaPromptStore.snooze();
      if (mounted) {
        setState(() => _showPwaBanner = false);
      }
      return;
    }

    await _pwaPromptStore.snooze(duration: const Duration(days: 1));
    if (!mounted) {
      return;
    }
    setState(() => _showPwaBanner = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pemasangan belum tersedia di browser ini.'),
      ),
    );
  }

  Future<void> _showIosInstallInstructions() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pasang di iPhone/iPad'),
        content: const Text(
          'Ketuk tombol Bagikan di Safari, lalu pilih “Tambah ke Layar '
          'Utama”. Ikon Salima akan muncul di layar utama.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _maybeShowGuideIntro() async {
    final store = widget.guideProgressStore ?? GuideProgressStore();
    final hasSeen = await store.hasSeenIntro(widget.user.id);
    if (!mounted || hasSeen) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => GuideIntroScreen(
          user: widget.user,
          onOpenTab: _selectTab,
          progressStore: store,
        ),
      ),
    );

    // Tutup lewat tombol, tombol kembali, atau swipe tetap dianggap sudah
    // melihat intro agar tidak muncul berulang di login berikutnya.
    await store.markIntroSeen(widget.user.id);
  }

  @override
  void dispose() {
    _tabFadeController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
    if (AppMotion.isReduced(context)) {
      _tabFadeController.value = 1;
    } else {
      _tabFadeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FadeTransition(
            opacity: _tabFade,
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                HomeTab(user: widget.user, onOpenTab: _selectTab),
                ProgressTab(user: widget.user),
                HistoryTab(user: widget.user),
                ProfileTab(user: widget.user, onOpenTab: _selectTab),
              ],
            ),
          ),
          if (_showPwaBanner)
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: PwaInstallBanner(
                    onInstall: _installPwa,
                    onDismiss: _dismissPwaBanner,
                    isInstalling: _isInstallingPwa,
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _SalimaBottomNav(
        selectedIndex: _selectedIndex,
        onSelected: _selectTab,
      ),
    );
  }
}

class _SalimaBottomNav extends StatelessWidget {
  const _SalimaBottomNav({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavItemData(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Beranda',
    ),
    _NavItemData(
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
      label: 'Perkembangan',
    ),
    _NavItemData(
      icon: Icons.history_outlined,
      selectedIcon: Icons.history_rounded,
      label: 'Riwayat',
    ),
    _NavItemData(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D13382D),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              for (var index = 0; index < _items.length; index++)
                Expanded(
                  child: _NavButton(
                    data: _items[index],
                    selected: selectedIndex == index,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      selected: selected,
      button: true,
      label: data.label,
      child: Material(
        color: selected ? colorScheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? data.selectedIcon : data.icon,
                  size: 22,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 3),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: AppMotion.fast,
                  width: selected ? 14 : 4,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
