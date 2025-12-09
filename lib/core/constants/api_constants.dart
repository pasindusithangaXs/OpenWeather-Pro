class ApiConstants {
  // OpenWeatherMap API
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String geoUrl = 'https://api.openweathermap.org/geo/1.0';
  static const String airPollutionUrl = 'https://api.openweathermap.org/data/2.5/air_pollution';
  static const String oneCallUrl = 'https://api.openweathermap.org/data/3.0/onecall';
  
  // API Endpoints
  static const String currentWeather = '/weather';
  static const String forecast = '/forecast';
  static const String forecastDaily = '/forecast/daily';
  static const String airPollution = '/air_pollution';
  static const String historical = '/onecall/timemachine';
  
  // API Key - Replace with your OpenWeatherMap API key
  static const String apiKey = 'b0e49e8c34cb2a66fffdb92877a546ce';
  
  // Map Layers
  static const String temperatureLayer = 'temp_new';
  static const String cloudsLayer = 'clouds_new';
  static const String precipitationLayer = 'precipitation_new';
  static const String windSpeedLayer = 'wind_new';
  
  // Request timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Cache duration
  static const Duration cacheDuration = Duration(minutes: 10);
}

