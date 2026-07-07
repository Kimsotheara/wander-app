import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/distance_format.dart';
import '../../core/utils/launchers.dart';
import '../../data/models/place.dart';
import '../../data/models/place_review.dart';
import '../../state/search_controller.dart';
import '../../state/settings_controller.dart';
import '../widgets/place_card.dart';
import '../widgets/place_photo.dart';
import '../widgets/primary_button.dart';

/// Photos, hours, directions and reviews for a single place.
///
/// Renders instantly from the list item, then fills in details (photos,
/// hours, reviews, contacts) once the details fetch lands.
class PlaceDetailScreen extends ConsumerWidget {
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(placeDetailsProvider(place.id));
    final resolved = details.valueOrNull == null
        ? place
        : place.mergeDetails(details.value!);
    final palette = context.palette;
    final unit = ref.watch(settingsProvider.select((s) => s.unit));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _PhotoHeader(place: resolved),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BadgeLine(place: resolved),
                  const SizedBox(height: 6),
                  Text(resolved.name, style: context.serif(30, height: 1.1)),
                  const SizedBox(height: 8),
                  _RatingLine(place: resolved, unit: unit),
                  const SizedBox(height: 18),
                  _ActionRow(place: resolved),
                  if (details.isLoading) ...[
                    const SizedBox(height: 24),
                    const Center(
                      child: CircularProgressIndicator(color: AppColors.ember),
                    ),
                  ],
                  if (resolved.summary != null) ...[
                    const SizedBox(height: 24),
                    Text('About', style: context.serif(22)),
                    const SizedBox(height: 8),
                    Text(
                      resolved.summary!,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                  if (resolved.address != null) ...[
                    const SizedBox(height: 20),
                    _InfoRow(
                      icon: Icons.place_outlined,
                      text: resolved.address!,
                    ),
                  ],
                  if (resolved.weekdayHours.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _HoursTile(hours: resolved.weekdayHours),
                  ],
                  if (resolved.reviews.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Reviews (${resolved.reviewCount ?? resolved.reviews.length})',
                      style: context.serif(22),
                    ),
                    const SizedBox(height: 4),
                    for (final review in resolved.reviews)
                      _ReviewTile(review: review),
                  ],
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        color: palette.background,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: 'Get Directions',
              icon: Icons.directions_rounded,
              onPressed: () => Launchers.openDirections(context, resolved),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final photoCount = place.photoNames.isEmpty ? 1 : place.photoNames.length;

    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: palette.background,
      automaticallyImplyLeading: false,
      leading: _CircleIcon(
        icon: Icons.arrow_back_rounded,
        onTap: () => Navigator.of(context).pop(),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FavoriteButton(place: place, size: 38),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: PageView.builder(
          itemCount: photoCount,
          itemBuilder: (context, index) => Stack(
            fit: StackFit.expand,
            children: [
              PlacePhoto(place: place, photoIndex: index, maxWidth: 900),
              // Legibility gradient behind the status bar icons.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Colors.black38, Colors.transparent],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Material(
        color: palette.background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 20, color: palette.ink),
          ),
        ),
      ),
    );
  }
}

class _BadgeLine extends StatelessWidget {
  const _BadgeLine({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final parts = [
      place.categoryLabel.toUpperCase(),
      if (place.priceLabel.isNotEmpty) place.priceLabel,
      if (place.openNow != null) place.openNow! ? 'OPEN NOW' : 'CLOSED',
    ];
    return Text(
      parts.join('  ·  '),
      style: TextStyle(
        color: place.openNow == false ? AppColors.emberDeep : AppColors.ember,
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.place, required this.unit});

  final Place place;
  final DistanceUnit unit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final parts = [
      if (place.reviewCount != null) '(${place.reviewCount} reviews)',
      if (place.distanceMeters != null)
        '${formatDistance(place.distanceMeters!, unit)} away',
    ];
    return Row(
      children: [
        if (place.rating != null) ...[
          const Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
          const SizedBox(width: 3),
          Text(
            place.rating!.toStringAsFixed(1),
            style: TextStyle(
              color: palette.ink,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            parts.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: palette.muted, fontSize: 13.5),
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionButton(
          icon: Icons.directions_rounded,
          label: 'Directions',
          onTap: () => Launchers.openDirections(context, place),
        ),
        if (place.phone != null)
          _ActionButton(
            icon: Icons.call_rounded,
            label: 'Call',
            onTap: () => Launchers.call(place.phone!),
          ),
        if (place.website != null)
          _ActionButton(
            icon: Icons.language_rounded,
            label: 'Website',
            onTap: () => Launchers.openWebsite(place.website!),
          ),
        _ActionButton(
          icon: Icons.ios_share_rounded,
          label: 'Share',
          onTap: () => Launchers.share(place),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: palette.card,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                children: [
                  Icon(icon, color: palette.brand, size: 21),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.ember),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: palette.muted, fontSize: 13.5, height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _HoursTile extends StatelessWidget {
  const _HoursTile({required this.hours});

  final List<String> hours;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(left: 28, bottom: 8),
        leading: const Icon(
          Icons.schedule_rounded,
          size: 18,
          color: AppColors.ember,
        ),
        title: Text(
          'Opening hours',
          style: TextStyle(color: palette.muted, fontSize: 13.5),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in hours)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: TextStyle(color: palette.faint, fontSize: 12.5),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final PlaceReview review;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.forest,
                child: Text(
                  review.authorInitial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '${review.author} · ${review.relativeTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.star_rounded, color: AppColors.gold, size: 15),
              const SizedBox(width: 2),
              Text(
                review.rating.toStringAsFixed(1),
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.muted,
                fontSize: 13,
                height: 1.55,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
