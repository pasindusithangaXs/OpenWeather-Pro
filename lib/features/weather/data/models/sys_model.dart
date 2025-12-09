import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/sys_entity.dart';

part 'sys_model.g.dart';

@JsonSerializable()
class SysModel extends SysEntity {
  @JsonKey(defaultValue: 0)
  @override
  final int sunrise;
  
  @JsonKey(defaultValue: 0)
  @override
  final int sunset;
  
  const SysModel({
    super.type,
    super.id,
    super.country,
    required this.sunrise,
    required this.sunset,
  }) : super(
    sunrise: sunrise,
    sunset: sunset,
  );
  
  factory SysModel.fromJson(Map<String, dynamic> json) =>
      _$SysModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$SysModelToJson(this);
}

