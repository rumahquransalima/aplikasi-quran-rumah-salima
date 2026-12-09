import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Satu pilihan pada bottom sheet filter.
class ProgressFilterOption<T> {
  const ProgressFilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Baris ringkas berisi chip filter aktif.
///
/// Chip disusun satu baris yang dapat digeser ke samping, sehingga filter
/// tidak turun menjadi beberapa baris dan mendorong grafik ke bawah lipatan.
/// Label yang terlalu panjang dipotong dengan elipsis dan tetap dapat dibaca
/// lewat tooltip.
class ProgressFilterBar extends StatelessWidget {
  const ProgressFilterBar({
    super.key,
    required this.periodLabel,
    required this.onPeriodTap,
    required this.categoryLabel,
    required this.onCategoryTap,
    this.branchLabel,
    this.onBranchTap,
    this.hasActiveFilters = false,
    this.onReset,
    this.periodIsActive = false,
    this.branchIsActive = false,
    this.categoryIsActive = false,
  });

  final String periodLabel;
  final VoidCallback onPeriodTap;
  final String categoryLabel;
  final VoidCallback onCategoryTap;
  final String? branchLabel;
  final VoidCallback? onBranchTap;
  final bool hasActiveFilters;
  final VoidCallback? onReset;

  /// Menandai filter yang berbeda dari pilihan bawaan.
  final bool periodIsActive;
  final bool branchIsActive;
  final bool categoryIsActive;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ProgressFilterChip(
            icon: Icons.event_note_outlined,
            label: 'Periode: $periodLabel',
            isActive: periodIsActive,
            onPressed: onPeriodTap,
          ),
          if (branchLabel != null) ...[
            const SizedBox(width: 8),
            _ProgressFilterChip(
              icon: Icons.account_tree_outlined,
              label: 'Cabang: $branchLabel',
              isActive: branchIsActive,
              onPressed: onBranchTap,
            ),
          ],
          const SizedBox(width: 8),
          _ProgressFilterChip(
            icon: Icons.category_outlined,
            label: 'Kategori: $categoryLabel',
            isActive: categoryIsActive,
            onPressed: onCategoryTap,
          ),
          if (hasActiveFilters && onReset != null) ...[
            const SizedBox(width: 4),
            TextButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text('Reset'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressFilterChip extends StatelessWidget {
  const _ProgressFilterChip({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: AppColors.ink,
      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
    );
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Tooltip(
        message: label,
        child: ActionChip(
          avatar: Icon(
            icon,
            size: 18,
            color: isActive ? AppColors.emeraldDeep : AppColors.inkMuted,
          ),
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          labelStyle: labelStyle,
          backgroundColor: isActive ? AppColors.emeraldMist : AppColors.paper,
          side: BorderSide(
            color: isActive ? AppColors.emeraldSoft : AppColors.outline,
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// Menampilkan bottom sheet pilihan filter dan mengembalikan nilai terpilih.
Future<T?> showProgressFilterSheet<T>({
  required BuildContext context,
  required String title,
  required List<ProgressFilterOption<T>> options,
  required T selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    builder: (sheetContext) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                child: Text(
                  title,
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = option.value == selected;
                    return ListTile(
                      title: Text(option.label),
                      selected: isSelected,
                      trailing: isSelected
                          ? const Icon(Icons.check, color: AppColors.emerald)
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option.value),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Peringatan bahwa angka dihitung dari sebagian data karena batas baris.
class ProgressTruncationBanner extends StatelessWidget {
  const ProgressTruncationBanner({super.key, this.maxRows = 20000});

  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: AppColors.goldInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Data pada filter ini sangat banyak. Angka dihitung dari '
              '${_formatCount(maxRows)} penilaian terbaru; persempit periode '
              'atau cabang untuk hasil lengkap.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.goldInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatCount(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }
}
