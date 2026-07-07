import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/place.dart';
import '../data/models/place_category.dart';
import 'providers.dart';
import 'settings_controller.dart';
import 'startup_controller.dart';

/// Everything the user has typed or toggled on the Search screen.
@immutable
class SearchFilters {
  const SearchFilters({
    this.query = '',
    this.category,
    this.openNow = false,
    this.topRated = false,
    this.priceLevel,
    this.radiusKm,
  });

  final String query;
  final PlaceCategory? category;
  final bool openNow;

  /// "Top rated" chip → server-side `minRating` of 4.5.
  final bool topRated;

  /// 1–4, or null for any price.
  final int? priceLevel;

  /// Overrides the default radius from Settings when set.
  final int? radiusKm;

  bool get isEmpty => query.trim().isEmpty && category == null;

  SearchFilters copyWith({
    String? query,
    PlaceCategory? Function()? category,
    bool? openNow,
    bool? topRated,
    int? Function()? priceLevel,
    int? radiusKm,
  }) {
    return SearchFilters(
      query: query ?? this.query,
      category: category != null ? category() : this.category,
      openNow: openNow ?? this.openNow,
      topRated: topRated ?? this.topRated,
      priceLevel: priceLevel != null ? priceLevel() : this.priceLevel,
      radiusKm: radiusKm ?? this.radiusKm,
    );
  }
}

final searchFiltersProvider =
    AutoDisposeNotifierProvider<SearchFiltersController, SearchFilters>(
  SearchFiltersController.new,
);

class SearchFiltersController extends AutoDisposeNotifier<SearchFilters> {
  @override
  SearchFilters build() => const SearchFilters();

  void setQuery(String query) => state = state.copyWith(query: query);

  void toggleCategory(PlaceCategory? category) {
    state = state.copyWith(
      category: () => state.category == category ? null : category,
    );
  }

  void toggleOpenNow() => state = state.copyWith(openNow: !state.openNow);

  void toggleTopRated() => state = state.copyWith(topRated: !state.topRated);

  void togglePriceLevel(int level) {
    state = state.copyWith(
      priceLevel: () => state.priceLevel == level ? null : level,
    );
  }

  void setRadiusKm(int radiusKm) => state = state.copyWith(radiusKm: radiusKm);
}

/// Debounced live results for the current [SearchFilters].
final searchResultsProvider =
    FutureProvider.autoDispose<List<Place>>((ref) async {
  final filters = ref.watch(searchFiltersProvider);
  if (filters.isEmpty) return const [];

  // Debounce: if filters change within the window this execution is
  // discarded by Riverpod and a fresh one starts.
  await Future<void>.delayed(const Duration(milliseconds: 400));

  final position = ref.read(currentPositionProvider);
  if (position == null) return const [];

  final defaultRadiusKm = ref.watch(settingsProvider.select((s) => s.radiusKm));
  final query = filters.query.trim().isEmpty
      ? filters.category!.label
      : filters.query.trim();

  final places = await ref.read(placesApiProvider).searchText(
        query: query,
        lat: position.latitude,
        lng: position.longitude,
        radiusMeters: (filters.radiusKm ?? defaultRadiusKm) * 1000.0,
        includedType: filters.category?.apiType,
        openNow: filters.openNow,
        minRating: filters.topRated ? 4.5 : null,
        priceLevel: filters.priceLevel,
      );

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
});

/// Full details for one place id; screens merge this over their list item.
final placeDetailsProvider =
    FutureProvider.autoDispose.family<Place, String>((ref, placeId) {
  return ref.watch(placesApiProvider).fetchDetails(placeId);
});
