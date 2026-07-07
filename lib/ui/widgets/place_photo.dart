import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/place.dart';
import '../../state/providers.dart';

/// A place photo with graceful loading/error states, falling back to the
/// category icon on a tinted background.
class PlacePhoto extends ConsumerWidget {
  const PlacePhoto({
    super.key,
    required this.place,
    this.photoIndex = 0,
    this.maxWidth = 400,
  });

  final Place place;
  final int photoIndex;

  /// Requested image width in px — keep small for list thumbnails.
  final int maxWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (photoIndex >= place.photoNames.length) return _Fallback(place: place);

    final url = ref.watch(placesApiProvider).photoUrl(
          place.photoNames[photoIndex],
          maxWidth: maxWidth,
        );
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    return Image.network(
      url,
      fit: BoxFit.cover,
      // Decode at display size to keep memory flat in long lists.
      cacheWidth: (maxWidth * devicePixelRatio).round(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return ColoredBox(color: context.palette.border);
      },
      errorBuilder: (context, error, stackTrace) => _Fallback(place: place),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ColoredBox(
      color: palette.border,
      child: Center(
        child: Icon(
          place.category?.icon ?? Icons.place_rounded,
          color: palette.faint,
          size: 28,
        ),
      ),
    );
  }
}
