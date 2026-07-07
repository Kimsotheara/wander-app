import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/place.dart';
import 'providers.dart';
import 'startup_controller.dart';

final favoritesProvider =
    NotifierProvider<FavoritesController, Map<String, Place>>(
  FavoritesController.new,
);

/// Whether one place is saved — granular so heart buttons only rebuild
/// for their own place.
final isSavedProvider = Provider.family<bool, String>(
  (ref, placeId) =>
      ref.watch(favoritesProvider.select((f) => f.containsKey(placeId))),
);

/// Saved places with live distances, nearest first.
final savedPlacesProvider = Provider<List<Place>>((ref) {
  final favorites = ref.watch(favoritesProvider).values;
  final position = ref.watch(currentPositionProvider);
  final location = ref.read(locationServiceProvider);

  final places = [
    for (final place in favorites)
      position == null
          ? place
          : place.withDistance(
              location.distanceBetween(
                position.latitude,
                position.longitude,
                place.lat,
                place.lng,
              ),
            ),
  ]..sort(
      (a, b) => (a.distanceMeters ?? double.infinity)
          .compareTo(b.distanceMeters ?? double.infinity),
    );
  return places;
});

class FavoritesController extends Notifier<Map<String, Place>> {
  static const _key = 'favorites.places';

  @override
  Map<String, Place> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const {};
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return {
      for (final json in list) json['id'] as String: Place.fromJson(json),
    };
  }

  void toggle(Place place) {
    final next = Map<String, Place>.of(state);
    if (next.remove(place.id) == null) {
      next[place.id] = place;
    }
    state = next;
    _persist();
  }

  void _persist() {
    final json = jsonEncode([for (final p in state.values) p.toJson()]);
    ref.read(sharedPreferencesProvider).setString(_key, json);
  }
}
