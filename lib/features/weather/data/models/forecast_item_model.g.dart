// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForecastItemModel _$ForecastItemModelFromJson(Map<String, dynamic> json) =>
    ForecastItemModel(
      dt: (json['dt'] as num?)?.toInt() ?? 0,
      main: MainModel.fromJson(json['main'] as Map<String, dynamic>),
      weather: (json['weather'] as List<dynamic>)
          .map((e) => WeatherModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      clouds: CloudsModel.fromJson(json['clouds'] as Map<String, dynamic>),
      wind: WindModel.fromJson(json['wind'] as Map<String, dynamic>),
      visibility: (json['visibility'] as num?)?.toInt() ?? 0,
      pop: (json['pop'] as num?)?.toDouble() ?? 0.0,
      sys: SysModel.fromJson(json['sys'] as Map<String, dynamic>),
      dtTxt: json['dt_txt'] as String? ?? '',
    );

Map<String, dynamic> _$ForecastItemModelToJson(ForecastItemModel instance) =>
    <String, dynamic>{
      'main': instance.main.toJson(),
      'weather': instance.weather.map((e) => e.toJson()).toList(),
      'clouds': instance.clouds.toJson(),
      'wind': instance.wind.toJson(),
      'sys': instance.sys.toJson(),
      'dt_txt': instance.dtTxt,
      'dt': instance.dt,
      'visibility': instance.visibility,
      'pop': instance.pop,
    };
