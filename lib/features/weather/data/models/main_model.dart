import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/main_entity.dart';

part 'main_model.g.dart';

@JsonSerializable()
class MainModel extends MainEntity {
  @JsonKey(defaultValue: 0.0)
  @override
  final double temp;
  
  @JsonKey(name: 'feels_like', defaultValue: 0.0)
  @override
  final double feelsLike;
  
  @JsonKey(name: 'temp_min', defaultValue: 0.0)
  @override
  final double tempMin;
  
  @JsonKey(name: 'temp_max', defaultValue: 0.0)
  @override
  final double tempMax;
  
  @JsonKey(defaultValue: 0)
  @override
  final int pressure;
  
  @JsonKey(defaultValue: 0)
  @override
  final int humidity;
  
  @JsonKey(name: 'sea_level')
  @override
  final double? seaLevel;
  
  @JsonKey(name: 'grnd_level')
  @override
  final double? grndLevel;
  
  const MainModel({
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    this.seaLevel,
    this.grndLevel,
  }) : super(
    temp: temp,
    feelsLike: feelsLike,
    tempMin: tempMin,
    tempMax: tempMax,
    pressure: pressure,
    humidity: humidity,
    seaLevel: seaLevel,
    grndLevel: grndLevel,
  );
  
  factory MainModel.fromJson(Map<String, dynamic> json) =>
      _$MainModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$MainModelToJson(this);
}

