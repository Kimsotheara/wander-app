import '../../state/settings_controller.dart';

/// "350 m" / "1.2 km" — or "980 ft" / "1.4 mi" for miles.
String formatDistance(double meters, DistanceUnit unit) {
  if (unit == DistanceUnit.miles) {
    final feet = meters * 3.28084;
    if (feet < 1000) return '${feet.round()} ft';
    return '${(meters / 1609.344).toStringAsFixed(1)} mi';
  }
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

/// Radius chip label, respecting the distance unit.
String formatRadiusKm(int radiusKm, DistanceUnit unit) {
  if (unit == DistanceUnit.miles) {
    final miles = radiusKm / 1.609344;
    return '${miles < 1 ? miles.toStringAsFixed(1) : miles.round()} mi';
  }
  return '$radiusKm km';
}
