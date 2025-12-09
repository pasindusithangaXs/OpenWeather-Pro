import 'package:equatable/equatable.dart';
import 'coord_entity.dart';
import 'weather_entity.dart';
import 'main_entity.dart';
import 'wind_entity.dart';
import 'clouds_entity.dart';
import 'sys_entity.dart';

class CurrentWeatherEntity extends Equatable {
  final CoordEntity coord;
  final List<WeatherEntity> weather;
  final String base;
  final MainEntity main;
  final int visibility;
  final WindEntity wind;
  final CloudsEntity clouds;
  final int dt;
  final SysEntity sys;
  final int timezone;
  final int id;
  final String name;
  final int cod;
  
  const CurrentWeatherEntity({
    required this.coord,
    required this.weather,
    required this.base,
    required this.main,
    required this.visibility,
    required this.wind,
    required this.clouds,
    required this.dt,
    required this.sys,
    required this.timezone,
    required this.id,
    required this.name,
    required this.cod,
  });
  
  @override
  List<Object?> get props => [
    coord,
    weather,
    base,
    main,
    visibility,
    wind,
    clouds,
    dt,
    sys,
    timezone,
    id,
    name,
    cod,
  ];
}

