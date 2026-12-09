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
/// Chip dibungkus dengan [Wrap] sehingga label panjang tidak terpotong dan
/// tetap dapat dijangkau pada layar sempit tanpa mendorong grafik jauh ke
/// bawah lipatan.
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
  });

  final String periodLabel;
  final VoidCallback onPeriodTap;
  final String categoryLabel;
  final VoidCallback onCategoryTap;
  final String? branchLabel;
  final VoidCallback? onBranchTap;
  final bool hasActiveFilters;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: AppColors.ink,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ActionChip(
            avatar: const Icon(Icons.event_note_outlined, size: 18),
            label: Text('Periode: $periodLabel'),
            labelStyle: labelStyle,
            backgroundColor: AppColors.paper,
            side: const BorderSide(color: AppColors.outline),
            onPressed: onPeriodTap,
          ),
          if (branchLabel != null)
            ActionChip(
              avatar: const Icon(Icons.account_tree_outlined, size: 18),
              label: Text('Cabang: $branchLabel'),
              labelStyle: labelStyle,
              backgroundColor: AppColors.paper,
              side: const BorderSide(color: AppColors.outline),
              onPressed: onBranchTap,
            ),
          ActionChip(
            avatar: const Icon(Icons.category_outlined, size: 18),
            label: Text('Kategori: $categoryLabel'),
            labelStyle: labelStyle,
            backgroundColor: AppColors.paper,
            side: const BorderSide(color: AppColors.outline),
            onPressed: onCategoryTap,
          ),
          if (hasActiveFilters && onReset != null)
            TextButton(
              onPressed: onReset,
              child: const Text('Reset'),
            ),
        ],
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
                  style: Theme.of(sheetContext).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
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
                      onTap: () =>
                          Navigator.of(sheetContext).pop(option.value),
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
