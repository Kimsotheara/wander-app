import 'package:flutter_test/flutter_test.dart';
import 'package:wander/core/utils/distance_format.dart';
import 'package:wander/data/models/place.dart';
import 'package:wander/data/models/place_category.dart';
import 'package:wander/state/settings_controller.dart';

void main() {
  group('formatDistance', () {
    test('metric under and over 1 km', () {
      expect(formatDistance(350, DistanceUnit.kilometers), '350 m');
      expect(formatDistance(1234, DistanceUnit.kilometers), '1.2 km');
    });

    test('miles under and over 1000 ft', () {
      expect(formatDistance(100, DistanceUnit.miles), '328 ft');
      expect(formatDistance(2500, DistanceUnit.miles), '1.6 mi');
    });
  });

  group('PlaceCategory.fromTypes', () {
    test('maps primary and alias types', () {
      expect(PlaceCategory.fromTypes(['restaurant']), PlaceCategory.restaurant);
      expect(PlaceCategory.fromTypes(['coffee_shop']), PlaceCategory.cafe);
      expect(
        PlaceCategory.fromTypes(['lodging', 'establishment']),
        PlaceCategory.hotel,
      );
      expect(PlaceCategory.fromTypes(['unknown_type']), isNull);
    });
  });

  group('Place', () {
    test('parses a Places API (New) payload', () {
      final place = Place.fromApi({
        'id': 'abc123',
        'displayName': {'text': 'Seniman Coffee'},
        'location': {'latitude': -8.5069, 'longitude': 115.2625},
        'types': ['cafe', 'food'],
        'rating': 4.7,
        'userRatingCount': 3120,
        'priceLevel': 'PRICE_LEVEL_MODERATE',
        'currentOpeningHours': {'openNow': true},
        'formattedAddress': 'Jl. Sriwedari No.5, Ubud',
        'photos': [
          {'name': 'places/abc123/photos/xyz'},
        ],
      });

      expect(place.id, 'abc123');
      expect(place.name, 'Seniman Coffee');
      expect(place.category, PlaceCategory.cafe);
      expect(place.rating, 4.7);
      expect(place.priceLevel, 2);
      expect(place.priceLabel, r'$$');
      expect(place.openNow, isTrue);
      expect(place.photoNames, hasLength(1));
    });

    test('favorites snapshot round-trips', () {
      const place = Place(
        id: 'p1',
        name: 'Paradise Resort',
        lat: 13.36,
        lng: 103.85,
        category: PlaceCategory.resort,
        rating: 4.4,
        priceLevel: 3,
        address: 'Somewhere nice',
      );

      final restored = Place.fromJson(place.toJson());

      expect(restored.id, place.id);
      expect(restored.name, place.name);
      expect(restored.category, PlaceCategory.resort);
      expect(restored.rating, 4.4);
      expect(restored.priceLabel, r'$$$');
      expect(restored.address, place.address);
    });

    test('withDistance keeps everything else', () {
      const place = Place(id: 'p2', name: 'ABC Restaurant', lat: 1, lng: 2);
      final measured = place.withDistance(350);
      expect(measured.distanceMeters, 350);
      expect(measured.name, place.name);
    });
  });
}
