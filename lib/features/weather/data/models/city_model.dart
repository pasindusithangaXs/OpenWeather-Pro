import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/city_entity.dart';
import 'coord_model.dart';

part 'city_model.g.dart';

@JsonSerializable(explicitToJson: true)
class CityModel extends CityEntity {
  @override
  final CoordModel coord;
  
  const CityModel({
    required super.id,
    required super.name,
    required this.coord,
    required super.country,
    required super.population,
    required super.timezone,
    required super.sunrise,
    required super.sunset,
  }) : super(coord: coord);
  
  factory CityModel.fromJson(Map<String, dynamic> json) =>
      _$CityModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$CityModelToJson(this);
}

