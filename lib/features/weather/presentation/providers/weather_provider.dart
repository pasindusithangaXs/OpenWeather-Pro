import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/di/injection_container.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/current_weather_entity.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/forecast_entity.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_entity.dart';

// Weather Repository Provider
final weatherRepositoryProvider = Provider((ref) {
  return InjectionContainer.weatherRepository;
});

// Current Weather Provider
final currentWeatherProvider = FutureProvider.family<CurrentWeatherEntity, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(weatherRepositoryProvider);
  
  return await repository.getCurrentWeather(
    lat: params['lat'] as double?,
    lon: params['lon'] as double?,
    cityName: params['cityName'] as String?,
  );
});

// Forecast Provider
final forecastProvider = FutureProvider.family<ForecastEntity, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(weatherRepositoryProvider);
  
  // Validate params
  final lat = params['lat'];
  final lon = params['lon'];
  final cityName = params['cityName'];
  
  if (lat == null && lon == null && cityName == null) {
    throw Exception('Either coordinates or city name must be provided for forecast');
  }
  
  return await repository.getForecast(
    lat: lat is num ? lat.toDouble() : lat as double?,
    lon: lon is num ? lon.toDouble() : lon as double?,
    cityName: cityName as String?,
  );
});

// Air Quality Provider
final airQualityProvider = FutureProvider.family<AQIEntity, Map<String, double>>((ref, params) async {
  final repository = ref.watch(weatherRepositoryProvider);
  
  return await repository.getAirQuality(
    lat: params['lat']!,
    lon: params['lon']!,
  );
});

// City Search Provider
final citySearchProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, query) async {
  // Require at least 2 characters to search
  if (query.isEmpty || query.trim().length < 2) return [];
  
  final repository = ref.watch(weatherRepositoryProvider);
  return await repository.searchCities(query.trim());
});

