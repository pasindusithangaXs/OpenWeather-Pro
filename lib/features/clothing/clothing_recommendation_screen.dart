import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/widgets/weather_icon_widget.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';

class ClothingRecommendationScreen extends ConsumerStatefulWidget {
  final double lat;
  final double lon;
  final String cityName;

  const ClothingRecommendationScreen({
    super.key,
    required this.lat,
    required this.lon,
    required this.cityName,
  });

  @override
  ConsumerState<ClothingRecommendationScreen> createState() => _ClothingRecommendationScreenState();
}

class _ClothingRecommendationScreenState extends ConsumerState<ClothingRecommendationScreen> {
  late final Map<String, dynamic> _cachedParams;

  @override
  void initState() {
    super.initState();
    _cachedParams = {
      'lat': widget.lat,
      'lon': widget.lon,
      'cityName': widget.cityName,
    };
  }

  @override
  Widget build(BuildContext context) {
    final weatherAsync = ref.watch(currentWeatherProvider(_cachedParams));
    final forecastAsync = ref.watch(forecastProvider(_cachedParams));

    return Scaffold(
      appBar: AppBar(
        title: Text('Clothing Recommendations - ${widget.cityName}'),
      ),
      body: weatherAsync.when(
        data: (weather) {
          return forecastAsync.when(
            data: (forecast) {
              // Calculate average rain chance from forecast
              final avgRainChance = forecast.list.isNotEmpty
                  ? forecast.list.map((item) => item.pop).reduce((a, b) => a + b) / forecast.list.length
                  : 0.0;

              // UV index would come from One Call API
              final uvIndex = 5;

              try {
                // Get weather condition and description for better rain detection
                final weatherMain = weather.weather.isNotEmpty
                    ? weather.weather[0].main.toLowerCase()
                    : 'clear';
                final weatherDescription = weather.weather.isNotEmpty
                    ? weather.weather[0].description.toLowerCase()
                    : '';
                final weatherIcon = weather.weather.isNotEmpty
                    ? weather.weather[0].icon
                    : null;
                
                // Combine main condition and description for better detection
                final weatherCondition = '$weatherMain $weatherDescription';
                
                // Check icon code for rain (09d, 09n, 10d, 10n are rain icons)
                final isRainIcon = weatherIcon != null && 
                    (weatherIcon.startsWith('09') || weatherIcon.startsWith('10'));
                
                final recommendations = WeatherUtils.getClothingRecommendations(
                  temperature: weather.main.temp,
                  rainChance: avgRainChance * 100, // Convert to percentage
                  windSpeed: weather.wind.speed,
                  uvIndex: uvIndex,
                  weatherCondition: weatherCondition,
                  weatherIcon: weatherIcon,
                  isRainIcon: isRainIcon,
                );

                final icon = weather.weather.isNotEmpty ? weather.weather[0].icon : null;
                
                final finalRecommendations = recommendations.isEmpty
                    ? ['Weather conditions are moderate. Dress comfortably.']
                    : recommendations;
                
                return _buildClothingContent(context, weather, icon, finalRecommendations, avgRainChance);
              } catch (e) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error generating recommendations',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        e.toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading forecast',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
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
              Text(
                'Error loading weather',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClothingContent(
    BuildContext context,
    dynamic weather,
    String? icon,
    List<String> recommendations,
    double avgRainChance,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Current Weather Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  WeatherIconWidget(conditionCode: icon, size: 80),
                  const SizedBox(height: 16),
                  Text(
                    WeatherUtils.formatTemperature(
                      weather.main.temp,
                      AppConstants.defaultTemperatureUnit,
                    ),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    weather.weather.isNotEmpty
                        ? weather.weather[0].description
                        : 'N/A',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildWeatherDetail(
                        Icons.water_drop,
                        'Rain Chance',
                        '${(avgRainChance * 100).toInt()}%',
                      ),
                      _buildWeatherDetail(
                        Icons.air,
                        'Wind',
                        WeatherUtils.formatWindSpeed(
                          weather.wind.speed,
                          AppConstants.defaultWindSpeedUnit,
                        ),
                      ),
                      _buildWeatherDetail(
                        Icons.wb_sunny,
                        'UV Index',
                        '5',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Recommendations
          Text(
            'Recommended Clothing',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...recommendations.map((recommendation) => _buildRecommendationCard(
            context,
            recommendation,
          )),
        ],
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(BuildContext context, String recommendation) {
    IconData icon;
    Color color;

    if (recommendation.toLowerCase().contains('warm') || recommendation.toLowerCase().contains('jacket')) {
      icon = Icons.checkroom;
      color = Colors.orange;
    } else if (recommendation.toLowerCase().contains('umbrella') || recommendation.toLowerCase().contains('rain')) {
      icon = Icons.beach_access;
      color = Colors.blue;
    } else if (recommendation.toLowerCase().contains('sunscreen') || recommendation.toLowerCase().contains('hat')) {
      icon = Icons.wb_sunny;
      color = Colors.yellow.shade700;
    } else if (recommendation.toLowerCase().contains('boots') || recommendation.toLowerCase().contains('snow')) {
      icon = Icons.ac_unit;
      color = Colors.lightBlue;
    } else {
      icon = Icons.check_circle;
      color = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          recommendation,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

