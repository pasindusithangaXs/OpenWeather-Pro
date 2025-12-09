import 'package:weathersphere_pro/features/weather/domain/entities/current_weather_entity.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/forecast_entity.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_entity.dart';

abstract class WeatherRepository {
  Future<CurrentWeatherEntity> getCurrentWeather({
    double? lat,
    double? lon,
    String? cityName,
  });
  
  Future<ForecastEntity> getForecast({
    double? lat,
    double? lon,
    String? cityName,
  });
  
  Future<AQIEntity> getAirQuality({
    required double lat,
    required double lon,
  });
  
  Future<List<Map<String, dynamic>>> searchCities(String query);
}



