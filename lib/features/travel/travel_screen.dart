import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/widgets/empty_state_widget.dart';
import 'package:weathersphere_pro/core/widgets/weather_icon_widget.dart';
import 'package:weathersphere_pro/core/widgets/animated_fade_in.dart';
import 'package:weathersphere_pro/core/widgets/animated_slide_in.dart';
import 'package:weathersphere_pro/core/widgets/animated_scale.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/search_city_screen.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/city_weather_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TravelScreen extends ConsumerStatefulWidget {
  const TravelScreen({super.key});

  @override
  ConsumerState<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends ConsumerState<TravelScreen> {
  List<Map<String, dynamic>> _travelCities = [];

  @override
  void initState() {
    super.initState();
    _loadTravelCities();
  }

  Future<void> _loadTravelCities() async {
    final prefs = await SharedPreferences.getInstance();
    final citiesJson = prefs.getStringList('travel_cities') ?? [];
    setState(() {
      _travelCities = citiesJson.map((json) {
        final parts = json.split('|');
        return {
          'name': parts[0],
          'lat': double.parse(parts[1]),
          'lon': double.parse(parts[2]),
          'country': parts.length > 3 ? parts[3] : '',
        };
      }).toList();
    });
  }

  Future<void> _saveTravelCities() async {
    final prefs = await SharedPreferences.getInstance();
    final citiesJson = _travelCities.map((city) {
      return '${city['name']}|${city['lat']}|${city['lon']}|${city['country']}';
    }).toList();
    await prefs.setStringList('travel_cities', citiesJson);
  }

  Future<void> _addCity() async {
    final selectedCity = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const SearchCityScreen(),
      ),
    );

    if (selectedCity != null && selectedCity.isNotEmpty) {
      // Ensure lat and lon are doubles
      final lat = (selectedCity['lat'] is num) 
          ? (selectedCity['lat'] as num).toDouble() 
          : double.tryParse(selectedCity['lat']?.toString() ?? '0') ?? 0.0;
      final lon = (selectedCity['lon'] is num) 
          ? (selectedCity['lon'] as num).toDouble() 
          : double.tryParse(selectedCity['lon']?.toString() ?? '0') ?? 0.0;
      
      final city = {
        'name': selectedCity['name']?.toString() ?? '',
        'lat': lat,
        'lon': lon,
        'country': selectedCity['country']?.toString() ?? '',
      };

      // Check if city already exists (by name and coordinates)
      final exists = _travelCities.any((c) => 
        c['name'] == city['name'] && 
        (c['lat'] as double).toStringAsFixed(4) == lat.toStringAsFixed(4) &&
        (c['lon'] as double).toStringAsFixed(4) == lon.toStringAsFixed(4)
      );

      if (!exists) {
        setState(() {
          _travelCities.add(city);
        });
        await _saveTravelCities();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${city['name']} added to travel list'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('City already in travel list'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  Future<void> _removeCity(int index) async {
    setState(() {
      _travelCities.removeAt(index);
    });
    await _saveTravelCities();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Planner'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addCity,
            tooltip: 'Add City',
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: _travelCities.isEmpty
          ? EmptyStateWidget(
              message: 'No cities in your travel list.\nTap the + button to add cities.',
              assetPath: 'assets/lottie/travel.json',
            )
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _travelCities.length,
                itemBuilder: (context, index) {
                  final city = _travelCities[index];
                  final cityKey = '${city['lat']}_${city['lon']}_${city['name']}';
                  
                  return AnimatedFadeIn(
                    delay: index * 0.1,
                    child: AnimatedSlideIn(
                      delay: index * 0.1,
                      beginOffset: const Offset(0.2, 0),
                      child: _TravelCityCard(
                        key: ValueKey(cityKey),
                        city: city,
                        index: index,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CityWeatherDetailsScreen(
                                lat: city['lat'] as double,
                                lon: city['lon'] as double,
                                cityName: city['name'] as String,
                              ),
                            ),
                          );
                        },
                        onDelete: () => _removeCity(index),
                      ),
                    ),
                  );
                },
              ),
            ),
      ),
      floatingActionButton: _travelCities.isEmpty
          ? FloatingActionButton.extended(
              onPressed: _addCity,
              icon: const Icon(Icons.add),
              label: const Text('Add City'),
            )
          : null,
    );
  }
}

class _TravelCityCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> city;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final int index;

  const _TravelCityCard({
    super.key,
    required this.city,
    required this.onTap,
    required this.onDelete,
    required this.index,
  });

  @override
  ConsumerState<_TravelCityCard> createState() => _TravelCityCardState();
}

class _TravelCityCardState extends ConsumerState<_TravelCityCard> {
  late final Map<String, dynamic> _cachedParams;

  @override
  void initState() {
    super.initState();
    _cachedParams = {
      'lat': widget.city['lat'],
      'lon': widget.city['lon'],
      'cityName': widget.city['name'],
    };
  }

  @override
  Widget build(BuildContext context) {
    final weatherAsync = ref.watch(currentWeatherProvider(_cachedParams));

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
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
            
            return Column(
              children: [
                // Hero Section with Gradient Background
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                        Theme.of(context).colorScheme.secondary.withValues(alpha: 0.6),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Decorative circles
                      Positioned(
                        top: -30,
                        right: -30,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -20,
                        left: -20,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // City Name and Location Icon
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.city['name'] as String,
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (widget.city['country'] != null && 
                                          (widget.city['country'] as String).isNotEmpty)
                                        Text(
                                          widget.city['country'] as String,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Colors.white.withValues(alpha: 0.9),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                // Delete Button
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                                  onPressed: widget.onDelete,
                                  tooltip: 'Remove from travel list',
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Weather Info Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Weather Icon
                                AnimatedScaleWidget(
                                  delay: widget.index * 0.1,
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: WeatherIconWidget(
                                      conditionCode: icon,
                                      size: 60,
                                    ),
                                  ),
                                ),
                                // Temperature and Condition
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedFadeIn(
                                        delay: widget.index * 0.1 + 0.2,
                                        child: Text(
                                          temp,
                                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            height: 1.0,
                                          ),
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      AnimatedFadeIn(
                                        delay: widget.index * 0.1 + 0.3,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            condition.toUpperCase(),
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            textAlign: TextAlign.end,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Bottom Info Section
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildInfoItem(
                        context,
                        Icons.thermostat,
                        'Feels like',
                        WeatherUtils.formatTemperature(
                          weather.main.feelsLike,
                          AppConstants.defaultTemperatureUnit,
                        ),
                      ),
                      _buildInfoItem(
                        context,
                        Icons.water_drop,
                        'Humidity',
                        '${weather.main.humidity}%',
                      ),
                      _buildInfoItem(
                        context,
                        Icons.air,
                        'Wind',
                        WeatherUtils.formatWindSpeed(
                          weather.wind.speed,
                          AppConstants.defaultWindSpeedUnit,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => Container(
            height: 200,
            padding: const EdgeInsets.all(16),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, _) => Container(
            height: 200,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 8),
                Text(
                  'Error loading weather',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  error.toString().split(':').first,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
