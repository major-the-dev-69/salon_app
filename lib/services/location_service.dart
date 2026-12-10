import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../core/utils/location_utils.dart';

class LocationService extends GetxService {
  final Rxn<Position> currentPosition = Rxn<Position>();
  final RxBool hasPermission = false.obs;

  Future<bool> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (serviceEnabled == false) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  
    final granted = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    hasPermission.value = granted;
    return granted;
  }

  Future<Position?> getCurrentPosition() async {
    final ok = await ensurePermission();
    if (!ok) return null;

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    currentPosition.value = pos;
    return pos;
  }

  double distanceMeters({
    required double lat1,
    required double lng1,
    required double lat2,
    required double lng2,
  }) {
    return LocationUtils.distanceInMeters(
      lat1: lat1,
      lng1: lng1,
      lat2: lat2,
      lng2: lng2,
    );
  }

  bool isWithinGeofence({
    required double lat,
    required double lng,
    required double centerLat,
    required double centerLng,
    double radiusMeters = 100.0,
  }) {
    return LocationUtils.isWithinGeofence(
      lat: lat,
      lng: lng,
      centerLat: centerLat,
      centerLng: centerLng,
      radiusMeters: radiusMeters,
    );
  }
}
