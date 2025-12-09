// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'aqi_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AQIModel _$AQIModelFromJson(Map<String, dynamic> json) => AQIModel(
      coord: CoordModel.fromJson(json['coord'] as Map<String, dynamic>),
      list: (json['list'] as List<dynamic>)
          .map((e) => AQIDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AQIModelToJson(AQIModel instance) => <String, dynamic>{
      'coord': instance.coord.toJson(),
      'list': instance.list.map((e) => e.toJson()).toList(),
    };
