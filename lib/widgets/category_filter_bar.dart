import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../repositories/product_repository.dart';

/// Bar filter kategori horizontal yang terhubung langsung ke ProductCubit.
class CategoryFilterBar extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    const categories = ProductRepository.categories;

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final entry = categories[index];
            final isSelected = entry.key == selectedCategory;

            return ChoiceChip(
              label: Text(entry.value),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.chipInactive,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.borderSoft,
              ),
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              onSelected: (_) {
                if (!isSelected) {
                  onCategorySelected(entry.key);
                }
              },
            );
          },
        ),
      ),
    );
  }
}
