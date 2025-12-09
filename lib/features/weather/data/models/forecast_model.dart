import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/forecast_entity.dart';
import 'forecast_item_model.dart';
import 'city_model.dart';

part 'forecast_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ForecastModel extends ForecastEntity {
  @override
  final List<ForecastItemModel> list;
  @override
  final CityModel city;
  
  const ForecastModel({
    required super.cod,
    required super.message,
    required super.cnt,
    required this.list,
    required this.city,
  }) : super(list: list, city: city);
  
  factory ForecastModel.fromJson(Map<String, dynamic> json) =>
      _$ForecastModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$ForecastModelToJson(this);
}

