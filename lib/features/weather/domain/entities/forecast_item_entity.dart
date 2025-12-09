import 'package:equatable/equatable.dart';
import 'weather_entity.dart';
import 'main_entity.dart';
import 'wind_entity.dart';
import 'clouds_entity.dart';
import 'sys_entity.dart';

class ForecastItemEntity extends Equatable {
  final int dt;
  final MainEntity main;
  final List<WeatherEntity> weather;
  final CloudsEntity clouds;
  final WindEntity wind;
  final int visibility;
  final double pop;
  final SysEntity sys;
  final String dtTxt;
  
  const ForecastItemEntity({
    required this.dt,
    required this.main,
    required this.weather,
    required this.clouds,
    required this.wind,
    required this.visibility,
    required this.pop,
    required this.sys,
    required this.dtTxt,
  });
  
  @override
  List<Object?> get props => [
    dt,
    main,
    weather,
    clouds,
    wind,
    visibility,
    pop,
    sys,
    dtTxt,
  ];
}

