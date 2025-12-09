import 'package:equatable/equatable.dart';
import 'coord_entity.dart';
import 'aqi_data_entity.dart';

class AQIEntity extends Equatable {
  final CoordEntity coord;
  final List<AQIDataEntity> list;
  
  const AQIEntity({
    required this.coord,
    required this.list,
  });
  
  @override
  List<Object?> get props => [coord, list];
}

