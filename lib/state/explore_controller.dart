import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/models/place.dart';
import '../data/models/place_category.dart';
import 'providers.dart';
import 'settings_controller.dart';
import 'startup_controller.dart';

/// Active category chip on the Explore map; null = All.
final exploreCategoryProvider = StateProvider<PlaceCategory?>((ref) => null);

final exploreControllerProvider =
    AsyncNotifierProvider<ExploreController, List<Place>>(
  ExploreController.new,
);

/// Loads nearby places for the Explore map.
///
/// Refetches when the category or the default radius changes, or when the
/// user moves far from the last fetch point; small movements only recompute
/// distances locally.
class ExploreController extends AsyncNotifier<List<Place>> {
  static const _refetchDistanceMeters = 1000.0;

  ({double lat, double lng})? _lastFetchCenter;

  @override
  Future<List<Place>> build() async {
    final category = ref.watch(exploreCategoryProvider);
    final radiusKm = ref.watch(settingsProvider.select((s) => s.radiusKm));

    ref.listen(currentPositionProvider, (_, position) {
      if (position != null) _onMoved(position);
    });

    final position = ref.read(currentPositionProvider);
    if (position == null) return const [];

    _lastFetchCenter = (lat: position.latitude, lng: position.longitude);
    final places = await ref.read(placesApiProvider).searchNearby(
          lat: position.latitude,
          lng: position.longitude,
          radiusMeters: radiusKm * 1000.0,
          includedTypes:
              category == null ? PlaceCategory.allApiTypes : [category.apiType],
        );
    return _sortedByDistance(places, position);
  }

  void _onMoved(Position position) {
    final center = _lastFetchCenter;
    if (center == null) {
      // First fix arrived after a fix-less start: do a full load.
      ref.invalidateSelf();
      return;
    }

    final moved = ref.read(locationServiceProvider).distanceBetween(
          center.lat,
          center.lng,
          position.latitude,
          position.longitude,
        );
    if (moved >= _refetchDistanceMeters) {
      ref.invalidateSelf();
    } else {
      // Cheap path: keep results, just refresh distances and re-sort.
      state = state.whenData((places) => _sortedByDistance(places, position));
    }
  }

  List<Place> _sortedByDistance(List<Place> places, Position position) {
    final location = ref.read(locationServiceProvider);
    return [
      for (final place in places)
        place.withDistance(
          location.distanceBetween(
            position.latitude,
            position.longitude,
            place.lat,
            place.lng,
          ),
        ),
    ]..sort((a, b) => a.distanceMeters!.compareTo(b.distanceMeters!));
  }
}
