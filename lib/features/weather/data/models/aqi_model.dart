import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_entity.dart';
import 'coord_model.dart';
import 'aqi_data_model.dart';

part 'aqi_model.g.dart';

@JsonSerializable(explicitToJson: true)
class AQIModel extends AQIEntity {
  @override
  final CoordModel coord;
  @override
  final List<AQIDataModel> list;
  
  const AQIModel({
    required this.coord,
    required this.list,
  }) : super(coord: coord, list: list);
  
  factory AQIModel.fromJson(Map<String, dynamic> json) =>
      _$AQIModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$AQIModelToJson(this);
}

