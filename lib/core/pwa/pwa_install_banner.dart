import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Kartu saran pemasangan PWA di bagian bawah layar.
///
/// Sengaja tidak menutupi navigasi bawah dan selalu bisa ditutup, sehingga
/// pengguna tidak terhalang saat sedang membaca data.
class PwaInstallBanner extends StatelessWidget {
  const PwaInstallBanner({
    super.key,
    required this.onInstall,
    required this.onDismiss,
    this.isInstalling = false,
  });

  final VoidCallback onInstall;
  final VoidCallback onDismiss;
  final bool isInstalling;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.duration(context, AppMotion.slow),
      curve: AppMotion.standard,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Semantics(
        container: true,
        liveRegion: true,
        label: 'Saran memasang aplikasi Salima di perangkat',
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.outline),
            boxShadow: AppColors.liftedShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldMist,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.install_mobile_rounded,
                      size: 22,
                      color: AppColors.emeraldDeep,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pasang Salima di perangkat',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Buka lebih cepat dari layar utama, seperti '
                          'aplikasi biasa.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    tooltip: 'Tutup saran pasang',
                    visualDensity: VisualDensity.compact,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton(
                    onPressed: isInstalling ? null : onDismiss,
                    child: const Text('Nanti saja'),
                  ),
                  FilledButton(
                    onPressed: isInstalling ? null : onInstall,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: Text(
                      isInstalling ? 'Menyiapkan…' : 'Pasang aplikasi',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
