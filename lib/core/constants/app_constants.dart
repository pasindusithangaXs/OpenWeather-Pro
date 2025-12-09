class AppConstants {
  // App Info
  static const String appName = 'WeatherSphere Pro';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String favoritesBox = 'favorites_box';
  static const String settingsBox = 'settings_box';
  static const String travelBox = 'travel_box';
  static const String historyBox = 'history_box';
  
  // Settings Keys
  static const String keyTheme = 'theme_mode';
  static const String keyTemperatureUnit = 'temperature_unit';
  static const String keyWindSpeedUnit = 'wind_speed_unit';
  static const String keyPressureUnit = 'pressure_unit';
  static const String keySoundsEnabled = 'sounds_enabled';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  
  // Default Values
  static const String defaultTemperatureUnit = 'celsius';
  static const String defaultWindSpeedUnit = 'kmh';
  static const String defaultPressureUnit = 'hpa';
  
  // Weather Thresholds
  static const double hotTemperatureThreshold = 30.0; // Celsius
  static const double coldTemperatureThreshold = 10.0; // Celsius
  static const double highWindSpeedThreshold = 20.0; // km/h
  static const double rainChanceThreshold = 30.0; // percentage
  static const double highUVIndexThreshold = 7.0;
  
  // AQI Thresholds
  static const int aqiGood = 50;
  static const int aqiModerate = 100;
  static const int aqiUnhealthySensitive = 150;
  static const int aqiUnhealthy = 200;
  static const int aqiVeryUnhealthy = 300;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // Refresh Intervals
  static const Duration weatherRefreshInterval = Duration(minutes: 15);
  static const Duration locationUpdateInterval = Duration(minutes: 5);
}

