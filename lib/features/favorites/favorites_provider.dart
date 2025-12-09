import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:weathersphere_pro/features/favorites/favorite_model.dart';

// Favorites Box Provider
final favoritesBoxProvider = FutureProvider<Box<FavoriteModel>>((ref) async {
  return await Hive.openBox<FavoriteModel>(AppConstants.favoritesBox);
});

// Favorites List Provider
final favoritesListProvider = StreamProvider<List<FavoriteModel>>((ref) async* {
  final box = await ref.watch(favoritesBoxProvider.future);
  
  yield box.values.toList();
  
  // Listen for changes
  yield* box.watch().map((_) => box.values.toList());
});

// Favorites Service Provider
final favoritesServiceProvider = Provider<FavoritesService>((ref) {
  return FavoritesService();
});

class FavoritesService {
  Future<Box<FavoriteModel>> _getBox() async {
    return await Hive.openBox<FavoriteModel>(AppConstants.favoritesBox);
  }
  
  Future<void> addFavorite(FavoriteModel favorite) async {
    final box = await _getBox();
    await box.put(favorite.id, favorite);
  }
  
  Future<void> removeFavorite(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
  
  Future<bool> isFavorite(String id) async {
    final box = await _getBox();
    return box.containsKey(id);
  }
  
  Future<List<FavoriteModel>> getFavorites() async {
    final box = await _getBox();
    return box.values.toList();
  }
  
  Future<void> clearFavorites() async {
    final box = await _getBox();
    await box.clear();
  }
}

