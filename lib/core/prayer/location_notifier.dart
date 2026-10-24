import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'location_service.dart';
import 'user_location.dart';

class LocationNotifier extends StateNotifier<AsyncValue<UserLocation>> {
  LocationNotifier() : super(const AsyncValue.loading()) {
    refreshLocation();
  }

  static const _latKey = 'user_lat';
  static const _lngKey = 'user_lng';
  static const _cityKey = 'user_city_name';
  static const _autoGpsKey = 'user_auto_gps';

  Future<void> refreshLocation() async {
    state = const AsyncValue.loading();
    try {
      final prefs = await SharedPreferences.getInstance();
      final isAutoGps = prefs.getBool(_autoGpsKey) ?? true;

      if (!isAutoGps) {
        final lat = prefs.getDouble(_latKey);
        final lng = prefs.getDouble(_lngKey);
        final city = prefs.getString(_cityKey);
        if (lat != null && lng != null && city != null) {
          state = AsyncValue.data(UserLocation(
            latitude: lat,
            longitude: lng,
            cityName: city,
            isAutoGPS: false,
          ));
          return;
        }
      }

      final loc = await LocationService.getCurrentLocation();
      state = AsyncValue.data(loc);
    } catch (_) {
      state = const AsyncValue.data(UserLocation.defaultLocation);
    }
  }

  Future<void> setPresetCity(UserLocation city) async {
    state = AsyncValue.data(city);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_latKey, city.latitude);
    await prefs.setDouble(_lngKey, city.longitude);
    await prefs.setString(_cityKey, city.cityName);
    await prefs.setBool(_autoGpsKey, false);
  }

  Future<void> enableAutoGPS() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoGpsKey, true);
    await refreshLocation();
  }
}

final locationNotifierProvider =
    StateNotifierProvider<LocationNotifier, AsyncValue<UserLocation>>((ref) {
  return LocationNotifier();
});
