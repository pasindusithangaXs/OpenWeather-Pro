import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/aqi_data_entity.dart';
import 'aqi_main_model.dart';
import 'aqi_components_model.dart';

part 'aqi_data_model.g.dart';

@JsonSerializable(explicitToJson: true)
class AQIDataModel extends AQIDataEntity {
  @override
  final AQIMainModel main;
  @override
  final AQIComponentsModel components;
  
  const AQIDataModel({
    required super.dt,
    required this.main,
    required this.components,
  }) : super(main: main, components: components);
  
  factory AQIDataModel.fromJson(Map<String, dynamic> json) =>
      _$AQIDataModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$AQIDataModelToJson(this);
}

