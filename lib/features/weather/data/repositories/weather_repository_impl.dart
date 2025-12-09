import 'package:weathersphere_pro/features/weather/domain/repositories/weather_repository.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/current_weather_entity.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/forecast_entity.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_entity.dart';
import 'package:weathersphere_pro/features/weather/data/datasources/weather_remote_datasource.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;
  
  WeatherRepositoryImpl({required this.remoteDataSource});
  @override
  Future<CurrentWeatherEntity> getCurrentWeather({
    double? lat, double? lon, String? cityName,
  }) async {
    return await remoteDataSource.getCurrentWeather(
      lat: lat, lon: lon, cityName: cityName,
    );
  }
  @override
  Future<ForecastEntity> getForecast({
    double? lat, double? lon, String? cityName,
  }) async {
    return await remoteDataSource.getForecast(
      lat: lat, lon: lon,  cityName: cityName,
    );
  }
  @override
  Future<AQIEntity> getAirQuality({
    required double lat,
    required double lon,
  }) async {
    return await remoteDataSource.getAirQuality(
      lat: lat,  lon: lon,
    );
  }
  @override
  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    return await remoteDataSource.searchCities(query);
  }
}



