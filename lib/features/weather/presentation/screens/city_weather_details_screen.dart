import 'dart:math' as math;
import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/widgets/loading_widget.dart';
import 'package:weathersphere_pro/core/widgets/error_widget.dart';
import 'package:weathersphere_pro/core/widgets/gradient_background.dart';
import 'package:weathersphere_pro/core/widgets/weather_icon_widget.dart';
import 'package:weathersphere_pro/core/widgets/animated_fade_in.dart';
import 'package:weathersphere_pro/core/widgets/animated_slide_in.dart';
import 'package:weathersphere_pro/core/widgets/animated_scale.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/utils/date_utils.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:weathersphere_pro/features/favorites/favorites_provider.dart';
import 'package:weathersphere_pro/features/favorites/favorite_model.dart';
import 'package:weathersphere_pro/core/widgets/uv_index_widget.dart';
import 'package:weathersphere_pro/core/widgets/cloud_coverage_gauge.dart';
import 'package:weathersphere_pro/core/widgets/sun_position_widget.dart';
import 'package:weathersphere_pro/core/widgets/wind_direction_compass.dart';
import 'package:share_plus/share_plus.dart';

class CityWeatherDetailsScreen extends ConsumerStatefulWidget {
  final double lat;
  final double lon;
  final String cityName;
  
  const CityWeatherDetailsScreen({
    super.key,
    required this.lat,
    required this.lon,
    required this.cityName,
  });
  
  @override
  ConsumerState<CityWeatherDetailsScreen> createState() => _CityWeatherDetailsScreenState();
}

class _CityWeatherDetailsScreenState extends ConsumerState<CityWeatherDetailsScreen> {
  late final Map<String, dynamic> _cachedParams;
  
  @override
  void initState() {
    super.initState();
    // Cache params once in initState to prevent recreation on every build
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
        title: Text(widget.cityName),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              // Use the already watched weatherAsync from the build method
              // Just use a simple icon button that reads the data when needed
              return IconButton(
                icon: const Icon(Icons.share),
                onPressed: () async {
                  // Get weather data when share is pressed
                  final weather = await ref.read(currentWeatherProvider(_cachedParams).future);
                  if (mounted) {
                    _shareWeather(context, weather);
                  }
                },
                tooltip: 'Share Weather',
              );
            },
          ),
          Consumer(
            builder: (context, ref, _) {
              return FutureBuilder<bool>(
                future: ref.read(favoritesServiceProvider).isFavorite(
                  '${widget.lat}_${widget.lon}',
                ),
                builder: (context, snapshot) {
                  final isFavorite = snapshot.data ?? false;
                  return IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    onPressed: () async {
                      final service = ref.read(favoritesServiceProvider);
                      if (isFavorite) {
                        await service.removeFavorite('${widget.lat}_${widget.lon}');
                      } else {
                        await service.addFavorite(
                          FavoriteModel(
                            id: '${widget.lat}_${widget.lon}',
                            name: widget.cityName,
                            lat: widget.lat,
                            lon: widget.lon,
                            country: '',
                            addedAt: DateTime.now(),
                          ),
                        );
                      }
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
      body: weatherAsync.when(
        data: (weather) {
          final weatherType = WeatherUtils.getWeatherIconType(
            weather.weather.isNotEmpty ? weather.weather[0].icon : null,
          );
          
          return GradientBackground(
            weatherType: weatherType,
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(currentWeatherProvider(_cachedParams));
                ref.invalidate(forecastProvider(_cachedParams));
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedFadeIn(
                      delay: 0.1,
                      child: AnimatedSlideIn(
                        delay: 0.1,
                        child: _buildCurrentWeatherCard(context, weather),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildActionButtons(context),
                    const SizedBox(height: 16),
                    _buildForecastSection(context, forecastAsync),
                    const SizedBox(height: 16),
                    AnimatedFadeIn(
                      delay: 0.3,
                      child: AnimatedSlideIn(
                        delay: 0.3,
                        beginOffset: const Offset(0, 0.2),
                        child: _buildDetailsCard(context, weather, forecastAsync),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildAdvancedWidgets(context, weather),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.refresh(currentWeatherProvider(_cachedParams)),
        ),
      ),
    );
  }
  
  Widget _buildCurrentWeatherCard(BuildContext context, dynamic weather) {
    final temp = WeatherUtils.formatTemperature(
      weather.main.temp,
      AppConstants.defaultTemperatureUnit,
    );
    final feelsLike = WeatherUtils.formatTemperature(
      weather.main.feelsLike,
      AppConstants.defaultTemperatureUnit,
    );
    final condition = weather.weather.isNotEmpty
        ? weather.weather[0].description
        : 'N/A';
    final icon = weather.weather.isNotEmpty ? weather.weather[0].icon : null;
    final dateTime = AppDateUtils.fromUnix(weather.dt);
    final timeOfDay = AppDateUtils.getTimeOfDay(dateTime);
    final dateStr = AppDateUtils.formatDateShort(dateTime);
    final isDay = WeatherUtils.isDayTime(
      dateTime,
      AppDateUtils.fromUnix(weather.sys.sunrise),
      AppDateUtils.fromUnix(weather.sys.sunset),
    );
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white.withValues(alpha: 0.95),
      child: Theme(
        data: Theme.of(context).copyWith(
          textTheme: Theme.of(context).textTheme.apply(
            bodyColor: Colors.black87,
            displayColor: Colors.black87,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
            // Time and Date Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  timeOfDay,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text(
                  dateStr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Main Weather Display Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Temperature and RealFeel
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedFadeIn(
                        delay: 0.1,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              temp,
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'RealFeel®',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    feelsLike,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AnimatedFadeIn(
                        delay: 0.2,
                        child: Text(
                          condition,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Right: Weather Icon
                AnimatedScaleWidget(
                  delay: 0.3,
                  child: WeatherIconWidget(
                    conditionCode: icon,
                    size: 100,
                    isDay: isDay,
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
  
  Widget _buildForecastSection(
    BuildContext context,
    AsyncValue forecastAsync,
  ) {
    return forecastAsync.when(
      data: (forecast) {
        if (forecast.list.isEmpty) {
          return Card(
            color: Colors.white.withOpacity(0.9),
            child: Theme(
              data: Theme.of(context).copyWith(
                textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: Colors.black87,
                  displayColor: Colors.black87,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'No forecast data available',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        
        return Card(
          color: Colors.white.withOpacity(0.9),
          child: Theme(
            data: Theme.of(context).copyWith(
              textTheme: Theme.of(context).textTheme.apply(
                bodyColor: Colors.black87,
                displayColor: Colors.black87,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '5-Day Forecast',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.black87,
                    ),
                  ),
                const SizedBox(height: 16),
                ...forecast.list.map((item) {
                  final dateTime = AppDateUtils.fromUnix(item.dt);
                  final isDay = dateTime.hour >= 6 && dateTime.hour < 20;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        // Weather Icon - more prominent
                        WeatherIconWidget(
                          conditionCode: item.weather.isNotEmpty
                              ? item.weather[0].icon
                              : null,
                          size: 50,
                          isDay: isDay,
                        ),
                        const SizedBox(width: 12),
                        // Date and Condition
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppDateUtils.formatDateTime(dateTime),
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.weather.isNotEmpty
                                    ? item.weather[0].description
                                    : 'N/A',
                                style: Theme.of(context).textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Temperature and Rain
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              WeatherUtils.formatTemperature(
                                item.main.temp,
                                AppConstants.defaultTemperatureUnit,
                              ),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.water_drop, size: 14, color: Colors.blue),
                                const SizedBox(width: 4),
                                Text(
                                  '${(item.pop * 100).toInt()}%',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
            ),
          ),
        );
      },
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => Card(
        color: Colors.white.withOpacity(0.9),
        child: Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(
              bodyColor: Colors.black87,
              displayColor: Colors.black87,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 8),
                Text(
                  'Error loading forecast',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.black87,
                  ),
                ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () {
                  ref.invalidate(forecastProvider(_cachedParams));
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildDetailsCard(BuildContext context, dynamic weather, AsyncValue forecastAsync) {
    final windDirection = WeatherUtils.getWindDirection(weather.wind.deg.toDouble());
    final windSpeed = WeatherUtils.formatWindSpeed(
      weather.wind.speed,
      AppConstants.defaultWindSpeedUnit,
    );
    final windGust = weather.wind.gust != null
        ? WeatherUtils.formatWindSpeed(
            weather.wind.gust!,
            AppConstants.defaultWindSpeedUnit,
          )
        : null;
    
    // Calculate dew point (approximation)
    final dewPoint = _calculateDewPoint(weather.main.temp, weather.main.humidity);
    
    return forecastAsync.when(
      data: (forecast) {
        // Get precipitation data from forecast
        double precipitation = 0.0;
        double rain = 0.0;
        double pop = 0.0;
        
        if (forecast.list.isNotEmpty) {
          // Calculate average probability of precipitation
          pop = forecast.list.map((item) => item.pop).reduce((a, b) => a + b) / forecast.list.length;
          // Note: Rain/precipitation data requires One Call API subscription
          // For free API, we'll show N/A
          precipitation = 0.0; // Not available in free API
          rain = 0.0; // Not available in free API
        }
        
        return _buildDetailsContent(
          context,
          weather,
          windDirection,
          windSpeed,
          windGust,
          dewPoint,
          pop,
          precipitation,
          rain,
        );
      },
      loading: () => Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white.withValues(alpha: 0.95),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, __) => _buildDetailsContent(
        context,
        weather,
        windDirection,
        windSpeed,
        windGust,
        dewPoint,
        0.0,
        0.0,
        0.0,
      ),
    );
  }
  
  Widget _buildDetailsContent(
    BuildContext context,
    dynamic weather,
    String windDirection,
    String windSpeed,
    String? windGust,
    double dewPoint,
    double pop,
    double precipitation,
    double rain,
  ) {
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white.withValues(alpha: 0.95),
      child: Theme(
        data: Theme.of(context).copyWith(
          textTheme: Theme.of(context).textTheme.apply(
            bodyColor: Colors.black87,
            displayColor: Colors.black87,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weather Details',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            // Two column layout matching the reference
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        context,
                        Icons.air,
                        'Wind',
                        '$windDirection $windSpeed',
                      ),
                      if (windGust != null) ...[
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          context,
                          Icons.flash_on,
                          'Wind Gusts',
                          windGust,
                        ),
                      ],
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        Icons.water_drop,
                        'Humidity',
                        '${weather.main.humidity}%',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        Icons.thermostat,
                        'Dew Point',
                        WeatherUtils.formatTemperature(
                          dewPoint,
                          AppConstants.defaultTemperatureUnit,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        Icons.cloud_queue,
                        'Probability of Precipitation',
                        '${(pop * 100).toInt()}%',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Right Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        context,
                        Icons.water_drop_outlined,
                        'Precipitation',
                        precipitation > 0 
                            ? '${precipitation.toStringAsFixed(1)} mm'
                            : 'N/A',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        Icons.water_drop,
                        'Rain',
                        rain > 0 
                            ? '${rain.toStringAsFixed(1)} mm'
                            : 'N/A',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        Icons.cloud,
                        'Cloud Cover',
                        '${weather.clouds.all}%',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        Icons.visibility,
                        'Visibility',
                        '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
  
  // Calculate dew point approximation
  double _calculateDewPoint(double temp, int humidity) {
    // Magnus formula approximation
    const a = 17.27;
    const b = 237.7;
    final alpha = ((a * temp) / (b + temp)) + (math.log(humidity / 100.0));
    return (b * alpha) / (a - alpha);
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/hourly_forecast',
                arguments: {
                  'lat': widget.lat,
                  'lon': widget.lon,
                  'cityName': widget.cityName,
                },
              );
            },
            icon: const Icon(Icons.access_time),
            label: const Text('Hourly Forecast'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/clothing',
                arguments: {
                  'lat': widget.lat,
                  'lon': widget.lon,
                  'cityName': widget.cityName,
                },
              );
            },
            icon: const Icon(Icons.checkroom),
            label: const Text('Clothing'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedWidgets(BuildContext context, dynamic weather) {
    // UV index would come from One Call API
    final uvIndex = 5;
    final cloudCoverage = weather.clouds.all;
    final sunrise = AppDateUtils.fromUnix(weather.sys.sunrise);
    final sunset = AppDateUtils.fromUnix(weather.sys.sunset);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Wind Direction Compass
        WindDirectionCompass(
          windDirection: weather.wind.deg.toDouble(),
          windSpeed: weather.wind.speed,
          windSpeedUnit: AppConstants.defaultWindSpeedUnit == 'kmh' ? 'km/h' : 'mph',
        ),
        const SizedBox(height: 16),
        // UV Index
        UVIndexWidget(uvIndex: uvIndex),
        const SizedBox(height: 16),
        // Cloud Coverage
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: CloudCoverageGauge(cloudCoverage: cloudCoverage),
          ),
        ),
        const SizedBox(height: 16),
        // Sun Position
        SunPositionWidget(
          sunrise: sunrise,
          sunset: sunset,
          currentTime: DateTime.now(),
        ),
      ],
    );
  }

  void _shareWeather(BuildContext context, dynamic weather) {
    final temp = WeatherUtils.formatTemperature(
      weather.main.temp,
      AppConstants.defaultTemperatureUnit,
    );
    final condition = weather.weather.isNotEmpty
        ? weather.weather[0].description
        : 'N/A';

    final shareText = '''
🌤️ Weather in ${widget.cityName}

Temperature: $temp
Condition: ${condition.toUpperCase()}
Humidity: ${weather.main.humidity}%
Wind: ${WeatherUtils.formatWindSpeed(weather.wind.speed, AppConstants.defaultWindSpeedUnit)}

Shared from WeatherSphere Pro
    ''';

    Share.share(shareText);
  }
  
  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

