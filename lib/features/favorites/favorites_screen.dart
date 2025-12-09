import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/widgets/empty_state_widget.dart';
import 'package:weathersphere_pro/core/widgets/weather_icon_widget.dart';
import 'package:weathersphere_pro/core/widgets/gradient_background.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:weathersphere_pro/features/favorites/favorites_provider.dart';
import 'package:weathersphere_pro/features/favorites/favorite_model.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/city_weather_details_screen.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesListProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: GradientBackground(
        child: favoritesAsync.when(
        data: (favorites) {
          if (favorites.isEmpty) {
            return EmptyStateWidget(
              message: 'No favorite cities yet.\nAdd cities to your favorites to see them here.',
              assetPath: 'assets/lottie/empty.json',
            );
          }
          
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(favoritesListProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final favorite = favorites[index];
                final params = {
                  'lat': favorite.lat,
                  'lon': favorite.lon,
                  'cityName': favorite.name,
                };
                
                return _FavoriteCityCard(
                  key: ValueKey(favorite.id),
                  favorite: favorite,
                  params: params,
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _FavoriteCityCard extends ConsumerStatefulWidget {
  final FavoriteModel favorite;
  final Map<String, dynamic> params;

  const _FavoriteCityCard({
    super.key,
    required this.favorite,
    required this.params,
  });

  @override
  ConsumerState<_FavoriteCityCard> createState() => _FavoriteCityCardState();
}

class _FavoriteCityCardState extends ConsumerState<_FavoriteCityCard> {
  late final Map<String, dynamic> _cachedParams;

  @override
  void initState() {
    super.initState();
    _cachedParams = widget.params;
  }

  @override
  Widget build(BuildContext context) {
    final weatherAsync = ref.watch(currentWeatherProvider(_cachedParams));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CityWeatherDetailsScreen(
                lat: widget.favorite.lat,
                lon: widget.favorite.lon,
                cityName: widget.favorite.name,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: weatherAsync.when(
            data: (weather) {
              final temp = WeatherUtils.formatTemperature(
                weather.main.temp,
                AppConstants.defaultTemperatureUnit,
              );
              final condition = weather.weather.isNotEmpty
                  ? weather.weather[0].description
                  : 'N/A';
              final icon = weather.weather.isNotEmpty
                  ? weather.weather[0].icon
                  : null;

              return Row(
                children: [
                  WeatherIconWidget(
                    conditionCode: icon,
                    size: 50,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.favorite.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (widget.favorite.country.isNotEmpty)
                          Text(
                            widget.favorite.country,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        const SizedBox(height: 4),
                        Text(
                          condition,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        temp,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final service = ref.read(favoritesServiceProvider);
                          await service.removeFavorite(widget.favorite.id);
                        },
                        color: Colors.red,
                        iconSize: 20,
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => ListTile(
              leading: const CircularProgressIndicator(),
              title: Text(widget.favorite.name),
              subtitle: Text(widget.favorite.country),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final service = ref.read(favoritesServiceProvider);
                  await service.removeFavorite(widget.favorite.id);
                },
                color: Colors.red,
              ),
            ),
            error: (error, _) => ListTile(
              leading: const Icon(Icons.location_city),
              title: Text(widget.favorite.name),
              subtitle: Text('Error loading weather'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final service = ref.read(favoritesServiceProvider);
                  await service.removeFavorite(widget.favorite.id);
                },
                color: Colors.red,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

