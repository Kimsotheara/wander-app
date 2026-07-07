import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/distance_format.dart';
import '../../data/models/place.dart';
import '../../data/models/place_category.dart';
import '../../state/search_controller.dart';
import '../../state/settings_controller.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/place_card.dart';

/// Keyword search with category, price, open-now and radius filters that
/// narrow results live.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final filters = ref.watch(searchFiltersProvider);
    final controller = ref.read(searchFiltersProvider.notifier);
    final results = ref.watch(searchResultsProvider);
    final settings = ref.watch(settingsProvider);
    final radiusKm = filters.radiusKm ?? settings.radiusKm;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search field with back button.
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back_rounded, color: palette.ink),
                  ),
                  Expanded(
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: palette.faint,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              autofocus: true,
                              onChanged: controller.setQuery,
                              textInputAction: TextInputAction.search,
                              style: TextStyle(
                                color: palette.ink,
                                fontSize: 14.5,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'Pizza, coffee, resort, fuel…',
                                hintStyle: TextStyle(
                                  color: palette.faint,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Category chips.
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final category in PlaceCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: CategoryChip.category(
                        category,
                        selected: filters.category == category,
                        onTap: () => controller.toggleCategory(category),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Open-now / rating / price filters.
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _FilterChip(
                    label: 'Open now',
                    icon: Icons.schedule_rounded,
                    selected: filters.openNow,
                    onTap: controller.toggleOpenNow,
                  ),
                  _FilterChip(
                    label: 'Top rated 4.5+',
                    icon: Icons.star_rounded,
                    selected: filters.topRated,
                    onTap: controller.toggleTopRated,
                  ),
                  for (var level = 1; level <= 4; level++)
                    _FilterChip(
                      label: r'$' * level,
                      selected: filters.priceLevel == level,
                      onTap: () => controller.togglePriceLevel(level),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Radius row.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'Radius',
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 32,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final option in Settings.radiusOptionsKm)
                            _FilterChip(
                              label: formatRadiusKm(option, settings.unit),
                              selected: radiusKm == option,
                              compact: true,
                              onTap: () => controller.setRadiusKm(option),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Divider(color: palette.border, height: 1),

            // Results.
            Expanded(child: _Results(results: results, filters: filters)),
          ],
        ),
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.results, required this.filters});

  final AsyncValue<List<Place>> results;
  final SearchFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;

    if (filters.isEmpty) {
      return const EmptyState(
        icon: Icons.travel_explore_rounded,
        title: 'Search nearby',
        message: 'Try "pizza", "coffee", "resort" — or pick a category above.',
      );
    }

    return results.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.ember),
      ),
      error: (error, _) => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: "Couldn't search",
        message: '$error',
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(searchResultsProvider),
      ),
      data: (places) {
        if (places.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No results',
            message: 'Nothing matched those filters nearby. Try widening '
                'the radius or removing a filter.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: places.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '${places.length} results nearby',
                  style: TextStyle(
                    color: palette.faint,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }
            final place = places[index - 1];
            return PlaceCard(place: place, subtitle: place.address);
          },
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? AppColors.forest : palette.card,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.forest : palette.border,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 14,
              vertical: compact ? 6 : 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 14,
                    color: selected ? AppColors.emberLight : palette.faint,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : palette.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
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
