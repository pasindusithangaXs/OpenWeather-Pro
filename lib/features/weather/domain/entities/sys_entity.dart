import 'package:equatable/equatable.dart';

class SysEntity extends Equatable {
  final int? type;
  final int? id;
  final String? country;
  final int sunrise;
  final int sunset;
  
  const SysEntity({
    this.type,
    this.id,
    this.country,
    required this.sunrise,
    required this.sunset,
  });
  
  @override
  List<Object?> get props => [type, id, country, sunrise, sunset];
}

