import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'user_location.dart';

class LocationService {
  /// Resolves the user's current GPS position and reverse geocodes the locality/city name.
  static Future<UserLocation> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return UserLocation.defaultLocation;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return UserLocation.defaultLocation;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return UserLocation.defaultLocation;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 6),
        ),
      );

      String cityName = 'الموقع الحالي';
      try {
        final placemarks = await Geocoding().placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final resolvedCity = place.locality ??
              place.subAdministrativeArea ??
              place.administrativeArea ??
              place.name;
          if (resolvedCity != null && resolvedCity.trim().isNotEmpty) {
            cityName = resolvedCity.trim();
          }
        }
      } catch (_) {
        // Fallback to "الموقع الحالي" if reverse geocoding fails or offline
      }

      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: cityName,
        isAutoGPS: true,
      );
    } catch (_) {
      return UserLocation.defaultLocation;
    }
  }
}
