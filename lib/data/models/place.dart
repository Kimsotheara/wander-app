import 'place_category.dart';
import 'place_review.dart';

/// An immutable place returned by the Places API (New).
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.category,
    this.rating,
    this.reviewCount,
    this.priceLevel,
    this.openNow,
    this.address,
    this.phone,
    this.website,
    this.googleMapsUri,
    this.summary,
    this.photoNames = const [],
    this.weekdayHours = const [],
    this.reviews = const [],
    this.distanceMeters,
  });

  /// Parses a place object from a Places API (New) response.
  factory Place.fromApi(Map<String, dynamic> json) {
    final displayName = json['displayName'] as Map<String, dynamic>?;
    final location = json['location'] as Map<String, dynamic>?;
    final openingHours = json['currentOpeningHours'] as Map<String, dynamic>?;
    final summary = json['editorialSummary'] as Map<String, dynamic>?;
    final types = (json['types'] as List?)?.cast<String>() ?? const <String>[];

    return Place(
      id: json['id'] as String,
      name: displayName?['text'] as String? ?? 'Unknown place',
      lat: (location?['latitude'] as num?)?.toDouble() ?? 0,
      lng: (location?['longitude'] as num?)?.toDouble() ?? 0,
      category: PlaceCategory.fromTypes(types),
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['userRatingCount'] as int?,
      priceLevel: parsePriceLevel(json['priceLevel'] as String?),
      openNow: openingHours?['openNow'] as bool?,
      address: json['formattedAddress'] as String?,
      phone: json['internationalPhoneNumber'] as String?,
      website: json['websiteUri'] as String?,
      googleMapsUri: json['googleMapsUri'] as String?,
      summary: summary?['text'] as String?,
      photoNames: [
        for (final photo in (json['photos'] as List?) ?? const [])
          (photo as Map<String, dynamic>)['name'] as String,
      ],
      weekdayHours:
          (openingHours?['weekdayDescriptions'] as List?)?.cast<String>() ??
              const [],
      reviews: [
        for (final review in (json['reviews'] as List?) ?? const [])
          PlaceReview.fromApi(review as Map<String, dynamic>),
      ],
    );
  }

  /// Restores a compact snapshot persisted by the favorites store.
  factory Place.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    return Place(
      id: json['id'] as String,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      category: categoryName == null
          ? null
          : PlaceCategory.values.asNameMap()[categoryName],
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int?,
      priceLevel: json['priceLevel'] as int?,
      address: json['address'] as String?,
      googleMapsUri: json['googleMapsUri'] as String?,
      photoNames: (json['photoNames'] as List?)?.cast<String>() ?? const [],
    );
  }

  final String id;
  final String name;
  final double lat;
  final double lng;
  final PlaceCategory? category;
  final double? rating;
  final int? reviewCount;

  /// 1 (inexpensive) … 4 (very expensive); null when unknown.
  final int? priceLevel;
  final bool? openNow;
  final String? address;
  final String? phone;
  final String? website;
  final String? googleMapsUri;
  final String? summary;
  final List<String> photoNames;
  final List<String> weekdayHours;
  final List<PlaceReview> reviews;

  /// Straight-line distance from the user; computed client-side.
  final double? distanceMeters;

  String get categoryLabel => category?.badgeLabel ?? 'Place';

  /// "$$"-style price tag; empty when price is unknown.
  String get priceLabel => priceLevel == null ? '' : r'$' * priceLevel!;

  Place withDistance(double meters) => _copy(distanceMeters: meters);

  /// Merges freshly fetched details into this (lighter) list item.
  Place mergeDetails(Place details) => details._copy(
        distanceMeters: distanceMeters,
        category: details.category ?? category,
      );

  Place _copy({double? distanceMeters, PlaceCategory? category}) {
    return Place(
      id: id,
      name: name,
      lat: lat,
      lng: lng,
      category: category ?? this.category,
      rating: rating,
      reviewCount: reviewCount,
      priceLevel: priceLevel,
      openNow: openNow,
      address: address,
      phone: phone,
      website: website,
      googleMapsUri: googleMapsUri,
      summary: summary,
      photoNames: photoNames,
      weekdayHours: weekdayHours,
      reviews: reviews,
      distanceMeters: distanceMeters ?? this.distanceMeters,
    );
  }

  /// Compact snapshot for local persistence (favorites).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lat': lat,
      'lng': lng,
      if (category != null) 'category': category!.name,
      if (rating != null) 'rating': rating,
      if (reviewCount != null) 'reviewCount': reviewCount,
      if (priceLevel != null) 'priceLevel': priceLevel,
      if (address != null) 'address': address,
      if (googleMapsUri != null) 'googleMapsUri': googleMapsUri,
      if (photoNames.isNotEmpty) 'photoNames': [photoNames.first],
    };
  }

  static int? parsePriceLevel(String? value) => switch (value) {
        'PRICE_LEVEL_INEXPENSIVE' => 1,
        'PRICE_LEVEL_MODERATE' => 2,
        'PRICE_LEVEL_EXPENSIVE' => 3,
        'PRICE_LEVEL_VERY_EXPENSIVE' => 4,
        _ => null,
      };
}
