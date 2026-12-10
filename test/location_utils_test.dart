import 'package:flutter_test/flutter_test.dart';
import 'package:go_service/core/utils/location_utils.dart';

void main() {
  group('LocationUtils', () {
    test('distanceInMeters returns 0 for identical coordinates', () {
      final d = LocationUtils.distanceInMeters(
        lat1: 28.6139,
        lng1: 77.2090,
        lat2: 28.6139,
        lng2: 77.2090,
      );
      expect(d, closeTo(0.0, 0.001));
    });

    test('isWithinGeofence returns true inside 100m and false outside', () {
      // ~55m north
      final inside = LocationUtils.isWithinGeofence(
        lat: 28.6144,
        lng: 77.2090,
        centerLat: 28.6139,
        centerLng: 77.2090,
        radiusMeters: 100,
      );
      expect(inside, isTrue);

      // ~550m north
      final outside = LocationUtils.isWithinGeofence(
        lat: 28.6189,
        lng: 77.2090,
        centerLat: 28.6139,
        centerLng: 77.2090,
        radiusMeters: 100,
      );
      expect(outside, isFalse);
    });
  });
}
