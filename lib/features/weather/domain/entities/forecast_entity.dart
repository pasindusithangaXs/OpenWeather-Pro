import 'package:equatable/equatable.dart';
import 'forecast_item_entity.dart';
import 'city_entity.dart';

class ForecastEntity extends Equatable {
  final String cod;
  final int message;
  final int cnt;
  final List<ForecastItemEntity> list;
  final CityEntity city;
  
  const ForecastEntity({
    required this.cod,
    required this.message,
    required this.cnt,
    required this.list,
    required this.city,
  });
  
  @override
  List<Object?> get props => [cod, message, cnt, list, city];
}

