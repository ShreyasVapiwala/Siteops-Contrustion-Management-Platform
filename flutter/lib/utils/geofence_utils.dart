import 'dart:math';

class GeofenceUtils {
  static const double _earthRadiusKm = 6371.0;

  /// Calculates the distance between two coordinates in meters using the Haversine formula.
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    var dLat = _degreesToRadians(lat2 - lat1);
    var dLon = _degreesToRadians(lon2 - lon1);

    var a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    var c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return _earthRadiusKm * c * 1000; // Convert to meters
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  /// Checks if a location is within a geofence radius.
  static bool isWithinGeofence(
    double currentLat,
    double currentLon,
    double siteLat,
    double siteLon,
    double radiusMeters,
  ) {
    double distance = calculateDistance(
      currentLat,
      currentLon,
      siteLat,
      siteLon,
    );
    return distance <= radiusMeters;
  }
}
