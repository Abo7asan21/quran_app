class UserLocation {
  final double latitude;
  final double longitude;
  final String cityName;
  final bool isAutoGPS;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    this.isAutoGPS = true,
  });

  static const defaultLocation = UserLocation(
    latitude: 33.3152,
    longitude: 44.3661,
    cityName: 'بغداد / النجف الأشرَف',
    isAutoGPS: false,
  );

  static const List<UserLocation> presetCities = [
    UserLocation(latitude: 33.3152, longitude: 44.3661, cityName: 'بغداد', isAutoGPS: false),
    UserLocation(latitude: 32.0000, longitude: 44.3167, cityName: 'النجف الأشرَف', isAutoGPS: false),
    UserLocation(latitude: 32.6160, longitude: 44.0250, cityName: 'كربلاء المقدسة', isAutoGPS: false),
    UserLocation(latitude: 21.4225, longitude: 39.8262, cityName: 'مكة المكرمة', isAutoGPS: false),
    UserLocation(latitude: 24.4672, longitude: 39.6112, cityName: 'المدينة المنورة', isAutoGPS: false),
    UserLocation(latitude: 34.6401, longitude: 50.8764, cityName: 'قم المقدسة', isAutoGPS: false),
    UserLocation(latitude: 36.2972, longitude: 59.6067, cityName: 'مشهد المقدسة', isAutoGPS: false),
    UserLocation(latitude: 33.8938, longitude: 35.5018, cityName: 'بيروت', isAutoGPS: false),
    UserLocation(latitude: 33.5138, longitude: 36.2765, cityName: 'دمشق', isAutoGPS: false),
    UserLocation(latitude: 29.3759, longitude: 47.9774, cityName: 'الكويت', isAutoGPS: false),
  ];

  UserLocation copyWith({
    double? latitude,
    double? longitude,
    String? cityName,
    bool? isAutoGPS,
  }) {
    return UserLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cityName: cityName ?? this.cityName,
      isAutoGPS: isAutoGPS ?? this.isAutoGPS,
    );
  }
}
