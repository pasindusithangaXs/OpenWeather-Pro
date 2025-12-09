import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/current_weather_entity.dart';
import 'weather_model.dart';
import 'coord_model.dart';
import 'main_model.dart';
import 'wind_model.dart';
import 'clouds_model.dart';
import 'sys_model.dart';

part 'current_weather_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CurrentWeatherModel extends CurrentWeatherEntity {
  @override
  final CoordModel coord;
  @override
  final List<WeatherModel> weather;
  @override
  final MainModel main;
  @override
  final WindModel wind;
  @override
  final CloudsModel clouds;
  @override
  final SysModel sys;
  
  const CurrentWeatherModel({
    required this.coord,
    required this.weather,
    required super.base,
    required this.main,
    required super.visibility,
    required this.wind,
    required this.clouds,
    required super.dt,
    required this.sys,
    required super.timezone,
    required super.id,
    required super.name,
    required super.cod,
  }) : super(
    coord: coord, weather: weather, main: main, wind: wind, clouds: clouds, sys: sys,
  );
  
  factory CurrentWeatherModel.fromJson(Map<String, dynamic> json) =>
      _$CurrentWeatherModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$CurrentWeatherModelToJson(this);
}

