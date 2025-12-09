import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/forecast_item_entity.dart';
import 'weather_model.dart';
import 'main_model.dart';
import 'wind_model.dart';
import 'clouds_model.dart';
import 'sys_model.dart';

part 'forecast_item_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ForecastItemModel extends ForecastItemEntity {
  @override
  final MainModel main;
  @override
  final List<WeatherModel> weather;
  @override
  final CloudsModel clouds;
  @override
  final WindModel wind;
  @override
  final SysModel sys;
  @JsonKey(name: 'dt_txt', defaultValue: '')
  @override
  final String dtTxt;
  
  @JsonKey(defaultValue: 0)
  @override
  final int dt;
  
  @JsonKey(defaultValue: 0)
  @override
  final int visibility;
  
  @JsonKey(defaultValue: 0.0)
  @override
  final double pop;
  
  const ForecastItemModel({
    required this.dt,
    required this.main,
    required this.weather,
    required this.clouds,
    required this.wind,
    required this.visibility,
    required this.pop,
    required this.sys,
    required this.dtTxt,
  }) : super(
    dt: dt,
    main: main,
    weather: weather,
    clouds: clouds,
    wind: wind,
    visibility: visibility,
    pop: pop,
    sys: sys,
    dtTxt: dtTxt,
  );
  
  factory ForecastItemModel.fromJson(Map<String, dynamic> json) =>
      _$ForecastItemModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$ForecastItemModelToJson(this);
}

