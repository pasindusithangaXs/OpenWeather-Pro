import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_components_entity.dart';

part 'aqi_components_model.g.dart';

@JsonSerializable()
class AQIComponentsModel extends AQIComponentsEntity {
  const AQIComponentsModel({
    required super.co,
    required super.no,
    required super.no2,
    required super.o3,
    required super.so2,
    required super.pm2_5,
    required super.pm10,
    required super.nh3,
  });
  
  factory AQIComponentsModel.fromJson(Map<String, dynamic> json) =>
      _$AQIComponentsModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$AQIComponentsModelToJson(this);
}

