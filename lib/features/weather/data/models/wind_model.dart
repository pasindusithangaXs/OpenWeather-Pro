import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/wind_entity.dart';

part 'wind_model.g.dart';

@JsonSerializable()
class WindModel extends WindEntity {
  @JsonKey(defaultValue: 0.0)
  @override
  final double speed;
  
  @JsonKey(defaultValue: 0)
  @override
  final int deg;
  
  const WindModel({
    required this.speed,
    required this.deg,
    super.gust,
  }) : super(
    speed: speed,
    deg: deg,
  );
  
  factory WindModel.fromJson(Map<String, dynamic> json) =>
      _$WindModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WindModelToJson(this);
}

