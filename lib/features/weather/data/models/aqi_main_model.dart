import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_main_entity.dart';

part 'aqi_main_model.g.dart';

@JsonSerializable()
class AQIMainModel extends AQIMainEntity {
  const AQIMainModel({
    required super.aqi,
  });
  
  factory AQIMainModel.fromJson(Map<String, dynamic> json) =>
      _$AQIMainModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$AQIMainModelToJson(this);
}

