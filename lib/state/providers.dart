import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/services/location_service.dart';
import '../data/services/places_api.dart';

/// Overridden with a real instance in `main()` before the app starts.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final placesApiProvider =
    Provider<PlacesApi>((ref) => PlacesApi(ref.watch(dioProvider)));

final locationServiceProvider =
    Provider<LocationService>((ref) => const LocationService());
