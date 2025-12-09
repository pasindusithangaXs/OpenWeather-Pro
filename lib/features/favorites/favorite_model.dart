import 'package:hive/hive.dart';

part 'favorite_model.g.dart';

@HiveType(typeId: 0)
class FavoriteModel extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final double lat;
  
  @HiveField(3)
  final double lon;
  
  @HiveField(4)
  final String country;
  
  @HiveField(5)
  final DateTime addedAt;
  
  FavoriteModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.country,
    required this.addedAt,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lat': lat,
      'lon': lon,
      'country': country,
      'addedAt': addedAt.toIso8601String(),
    };
  }
  
  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      id: json['id'],
      name: json['name'],
      lat: json['lat'],
      lon: json['lon'],
      country: json['country'],
      addedAt: DateTime.parse(json['addedAt']),
    );
  }
}

