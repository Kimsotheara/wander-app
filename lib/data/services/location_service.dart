import 'package:geolocator/geolocator.dart';

/// Where the app stands with regard to device location.
enum LocationStatus { serviceDisabled, denied, deniedForever, granted }

/// Wraps [Geolocator] so the rest of the app never touches the plugin
/// directly.
class LocationService {
  const LocationService();

  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 50,
  );

  Future<LocationStatus> checkStatus() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationStatus.serviceDisabled;
    }
    return _fromPermission(await Geolocator.checkPermission());
  }

  Future<LocationStatus> requestPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationStatus.serviceDisabled;
    }
    return _fromPermission(await Geolocator.requestPermission());
  }

  Future<Position> currentPosition() {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// Emits a new position every ~50 m of movement.
  Stream<Position> positionStream() =>
      Geolocator.getPositionStream(locationSettings: _settings);

  double distanceBetween(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  static LocationStatus _fromPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse =>
        LocationStatus.granted,
      LocationPermission.deniedForever => LocationStatus.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine =>
        LocationStatus.denied,
    };
  }
}
