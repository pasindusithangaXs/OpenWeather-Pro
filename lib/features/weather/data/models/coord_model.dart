import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/coord_entity.dart';

part 'coord_model.g.dart';

@JsonSerializable()
class CoordModel extends CoordEntity {
  const CoordModel({
    required super.lat,
    required super.lon,
  });
  
  factory CoordModel.fromJson(Map<String, dynamic> json) =>
      _$CoordModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$CoordModelToJson(this);
}

