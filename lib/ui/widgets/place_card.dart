import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/distance_format.dart';
import '../../data/models/place.dart';
import '../../state/favorites_controller.dart';
import '../../state/settings_controller.dart';
import '../screens/place_detail_screen.dart';
import 'place_photo.dart';

/// List row for a place: thumbnail, category, name, rating · distance ·
/// price, and a heart toggle — as in the design's results sheet.
class PlaceCard extends ConsumerWidget {
  const PlaceCard({super.key, required this.place, this.subtitle});

  final Place place;

  /// Optional extra line under the name (used by search results).
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final unit = ref.watch(settingsProvider.select((s) => s.unit));

    final metaParts = [
      if (place.rating != null) place.rating!.toStringAsFixed(1),
      if (place.distanceMeters != null)
        formatDistance(place.distanceMeters!, unit),
      if (place.priceLabel.isNotEmpty) place.priceLabel,
    ];

    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PlaceDetailScreen(place: place),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: PlacePhoto(place: place, maxWidth: 128),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.categoryLabel.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.ember,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: palette.faint, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (place.rating != null) ...[
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.gold,
                            size: 15,
                          ),
                          const SizedBox(width: 2),
                        ],
                        Flexible(
                          child: Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.muted,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FavoriteButton(place: place),
            ],
          ),
        ),
      ),
    );
  }
}

/// Heart toggle; only rebuilds when this place's saved state flips.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.place, this.size = 30});

  final Place place;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final saved = ref.watch(isSavedProvider(place.id));

    return Material(
      color: palette.background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => ref.read(favoritesProvider.notifier).toggle(place),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: size * 0.55,
            color: saved ? AppColors.ember : palette.faint,
          ),
        ),
      ),
    );
  }
}
