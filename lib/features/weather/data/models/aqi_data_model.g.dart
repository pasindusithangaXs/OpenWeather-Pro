// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'aqi_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AQIDataModel _$AQIDataModelFromJson(Map<String, dynamic> json) => AQIDataModel(
      dt: (json['dt'] as num).toInt(),
      main: AQIMainModel.fromJson(json['main'] as Map<String, dynamic>),
      components: AQIComponentsModel.fromJson(
          json['components'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AQIDataModelToJson(AQIDataModel instance) =>
    <String, dynamic>{
      'dt': instance.dt,
      'main': instance.main.toJson(),
      'components': instance.components.toJson(),
    };
