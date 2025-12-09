import 'package:equatable/equatable.dart';

class AQIMainEntity extends Equatable {
  final int aqi;
  
  const AQIMainEntity({
    required this.aqi,
  });
  
  @override
  List<Object?> get props => [aqi];
}

