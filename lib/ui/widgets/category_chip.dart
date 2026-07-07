import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/place_category.dart';

/// Pill filter chip with a category color dot, as in the design.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.elevated = false,
  });

  /// Convenience for a [PlaceCategory] chip.
  CategoryChip.category(
    PlaceCategory category, {
    super.key,
    required this.selected,
    required this.onTap,
    this.elevated = false,
  })  : label = category.label,
        dotColor = category.dotColor;

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  /// Adds a soft shadow — used on chips floating over the map.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = selected ? AppColors.forest : palette.card;
    final foreground = selected ? Colors.white : palette.ink;

    return Material(
      color: background,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.forest : palette.border,
          width: 1.5,
        ),
      ),
      elevation: elevated ? 3 : 0,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.emberLight : dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
