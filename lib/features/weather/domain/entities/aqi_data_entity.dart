import 'package:equatable/equatable.dart';
import 'aqi_main_entity.dart';
import 'aqi_components_entity.dart';

class AQIDataEntity extends Equatable {
  final int dt;
  final AQIMainEntity main;
  final AQIComponentsEntity components;
  
  const AQIDataEntity({
    required this.dt,
    required this.main,
    required this.components,
  });
  
  @override
  List<Object?> get props => [dt, main, components];
}

