import 'package:dio/dio.dart';

import '../../core/config/app_config.dart';
import '../models/place.dart';

/// A user-presentable Places API failure.
class PlacesApiException implements Exception {
  const PlacesApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thin client for the Google Places API (New).
///
/// https://developers.google.com/maps/documentation/places/web-service/op-overview
class PlacesApi {
  PlacesApi(this._dio);

  final Dio _dio;

  static const _host = 'https://places.googleapis.com/v1';

  /// Fields fetched for list results — keep this lean, it drives billing.
  static const _listFieldMask =
      'places.id,places.displayName,places.location,places.types,'
      'places.rating,places.userRatingCount,places.priceLevel,'
      'places.currentOpeningHours.openNow,places.formattedAddress,'
      'places.photos.name';

  static const _detailFieldMask =
      'id,displayName,location,types,rating,userRatingCount,priceLevel,'
      'currentOpeningHours,formattedAddress,internationalPhoneNumber,'
      'websiteUri,googleMapsUri,editorialSummary,photos.name,reviews';

  /// Places around a point, ranked by distance.
  Future<List<Place>> searchNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    List<String>? includedTypes,
  }) async {
    final data = await _post(
      '/places:searchNearby',
      fieldMask: _listFieldMask,
      body: {
        if (includedTypes != null && includedTypes.isNotEmpty)
          'includedTypes': includedTypes,
        'maxResultCount': 20,
        'rankPreference': 'DISTANCE',
        'locationRestriction': {
          'circle': {
            'center': {'latitude': lat, 'longitude': lng},
            'radius': radiusMeters.clamp(1, 50000),
          },
        },
      },
    );
    return _parsePlaces(data);
  }

  /// Free-text search biased around a point, with optional server-side
  /// filters.
  Future<List<Place>> searchText({
    required String query,
    required double lat,
    required double lng,
    required double radiusMeters,
    String? includedType,
    bool openNow = false,
    double? minRating,
    int? priceLevel,
  }) async {
    final data = await _post(
      '/places:searchText',
      fieldMask: _listFieldMask,
      body: {
        'textQuery': query,
        'maxResultCount': 20,
        if (includedType != null) 'includedType': includedType,
        if (openNow) 'openNow': true,
        if (minRating != null) 'minRating': minRating,
        if (priceLevel != null) 'priceLevels': [_priceLevelName(priceLevel)],
        'locationBias': {
          'circle': {
            'center': {'latitude': lat, 'longitude': lng},
            'radius': radiusMeters.clamp(1, 50000),
          },
        },
      },
    );
    return _parsePlaces(data);
  }

  /// Full details for one place (photos, hours, reviews, contacts).
  Future<Place> fetchDetails(String placeId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_host/places/$placeId',
        options: _options(_detailFieldMask),
      );
      return Place.fromApi(response.data!);
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  /// Public URL for a photo resource name returned by search results.
  String photoUrl(String photoName, {int maxWidth = 900}) {
    return '$_host/$photoName/media'
        '?key=${AppConfig.mapsApiKey}&maxWidthPx=$maxWidth';
  }

  Future<Map<String, dynamic>> _post(
    String path, {
    required String fieldMask,
    required Map<String, dynamic> body,
  }) async {
    if (!AppConfig.hasMapsApiKey) {
      throw const PlacesApiException(
        'No Google Maps API key configured. Run the app with '
        '--dart-define=MAPS_API_KEY=YOUR_KEY.',
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '$_host$path',
        data: body,
        options: _options(fieldMask),
      );
      return response.data ?? const {};
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  Options _options(String fieldMask) {
    return Options(
      headers: {
        'X-Goog-Api-Key': AppConfig.mapsApiKey,
        'X-Goog-FieldMask': fieldMask,
      },
      contentType: Headers.jsonContentType,
    );
  }

  static List<Place> _parsePlaces(Map<String, dynamic> data) {
    return [
      for (final place in (data['places'] as List?) ?? const [])
        Place.fromApi(place as Map<String, dynamic>),
    ];
  }

  static String _priceLevelName(int level) => switch (level) {
        1 => 'PRICE_LEVEL_INEXPENSIVE',
        2 => 'PRICE_LEVEL_MODERATE',
        3 => 'PRICE_LEVEL_EXPENSIVE',
        _ => 'PRICE_LEVEL_VERY_EXPENSIVE',
      };

  static PlacesApiException _toException(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final message = (data['error'] as Map<String, dynamic>?)?['message'];
      if (message is String && message.isNotEmpty) {
        return PlacesApiException(message);
      }
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        const PlacesApiException(
          'No internet connection. Check your network and try again.',
        ),
      _ => const PlacesApiException(
          'Could not load places right now. Please try again.',
        ),
    };
  }
}
