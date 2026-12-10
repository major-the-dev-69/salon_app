import 'dart:math' as math;

abstract class LocationUtils {
  static const double _earthRadiusMeters = 6371000.0;

  /// Calculates the Haversine distance in meters between two coordinates.
  static double distanceInMeters({
    required double lat1,
    required double lng1,
    required double lat2,
    required double lng2,
  }) {
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  /// Checks whether ([lat], [lng]) is within [radiusMeters] of ([centerLat], [centerLng]).
  static bool isWithinGeofence({
    required double lat,
    required double lng,
    required double centerLat,
    required double centerLng,
    double radiusMeters = 100.0,
  }) {
    final distance = distanceInMeters(
      lat1: lat,
      lng1: lng,
      lat2: centerLat,
      lng2: centerLng,
    );
    return distance <= radiusMeters;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
}
