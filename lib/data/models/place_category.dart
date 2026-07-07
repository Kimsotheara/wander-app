import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The place categories Wander can discover, each mapped to a
/// Google Places API (New) place type.
enum PlaceCategory {
  tours(
    'Tours',
    'tourist_attraction',
    Icons.attractions_rounded,
    AppColors.forestLight,
    150,
  ),
  restaurant(
    'Restaurants',
    'restaurant',
    Icons.restaurant_rounded,
    AppColors.ember,
    25,
  ),
  cafe('Cafes', 'cafe', Icons.local_cafe_rounded, Color(0xFFB07B2E), 45),
  pub('Pubs', 'bar', Icons.sports_bar_rounded, AppColors.emberDeep, 15),
  hotel('Hotels', 'hotel', Icons.hotel_rounded, Color(0xFF3E6B9B), 210),
  resort(
    'Resorts',
    'resort_hotel',
    Icons.beach_access_rounded,
    Color(0xFF2E8B94),
    190,
  ),
  guestHouse(
    'Guest Houses',
    'guest_house',
    Icons.cottage_rounded,
    Color(0xFF5E8C61),
    120,
  ),
  park('Parks', 'park', Icons.park_rounded, Color(0xFF4C8C4A), 100),
  attractionMall(
    'Shopping',
    'shopping_mall',
    Icons.local_mall_rounded,
    Color(0xFF9B5EA0),
    290,
  ),
  supermarket(
    'Markets',
    'supermarket',
    Icons.local_grocery_store_rounded,
    Color(0xFF7A6FB0),
    260,
  ),
  fuel(
    'Fuel',
    'gas_station',
    Icons.local_gas_station_rounded,
    Color(0xFF8A8072),
    55,
  ),
  atm('ATMs', 'atm', Icons.local_atm_rounded, Color(0xFF3E7C6F), 165),
  bank('Banks', 'bank', Icons.account_balance_rounded, Color(0xFF37655D), 175),
  hospital(
    'Hospitals',
    'hospital',
    Icons.local_hospital_rounded,
    Color(0xFFB0483C),
    0,
  ),
  pharmacy(
    'Pharmacies',
    'pharmacy',
    Icons.medication_rounded,
    Color(0xFFC2645A),
    340,
  );

  const PlaceCategory(
    this.label,
    this.apiType,
    this.icon,
    this.dotColor,
    this.markerHue,
  );

  /// Chip / list label, e.g. "Restaurants".
  final String label;

  /// The primary Places API (New) type used in `includedTypes`.
  final String apiType;

  final IconData icon;

  /// Small accent dot shown on filter chips.
  final Color dotColor;

  /// Hue for [BitmapDescriptor.defaultMarkerWithHue] (0–360).
  final double markerHue;

  /// Singular label for badges, e.g. "Restaurant".
  String get badgeLabel => switch (this) {
        tours => 'Tour',
        restaurant => 'Restaurant',
        cafe => 'Cafe',
        pub => 'Pub',
        hotel => 'Hotel',
        resort => 'Resort',
        guestHouse => 'Guest House',
        park => 'Park',
        attractionMall => 'Shopping',
        supermarket => 'Market',
        fuel => 'Fuel Station',
        atm => 'ATM',
        bank => 'Bank',
        hospital => 'Hospital',
        pharmacy => 'Pharmacy',
      };

  /// All API types, used when searching with no category filter.
  static final List<String> allApiTypes =
      values.map((c) => c.apiType).toList(growable: false);

  static final Map<String, PlaceCategory> _byType = {
    for (final c in values) c.apiType: c,
    // Common aliases returned by the API.
    'pub': pub,
    'coffee_shop': cafe,
    'lodging': hotel,
    'bed_and_breakfast': guestHouse,
    'drugstore': pharmacy,
    'grocery_store': supermarket,
    'department_store': attractionMall,
    'national_park': park,
    'historical_landmark': tours,
    'museum': tours,
  };

  /// Best-effort mapping of an API `types` list back to a category.
  static PlaceCategory? fromTypes(Iterable<String> types) {
    for (final type in types) {
      final match = _byType[type];
      if (match != null) return match;
    }
    return null;
  }
}
