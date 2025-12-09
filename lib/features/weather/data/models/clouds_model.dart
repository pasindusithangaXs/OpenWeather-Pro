import 'package:json_annotation/json_annotation.dart';
import 'package:weathersphere_pro/features/weather/domain/entities/clouds_entity.dart';

part 'clouds_model.g.dart';

@JsonSerializable()
class CloudsModel extends CloudsEntity {
  @JsonKey(defaultValue: 0)
  @override
  final int all;
  
  const CloudsModel({
    required this.all,
  }) : super(all: all);
  
  factory CloudsModel.fromJson(Map<String, dynamic> json) =>
      _$CloudsModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$CloudsModelToJson(this);
}

