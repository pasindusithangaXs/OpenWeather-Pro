import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/widgets/weather_icon_widget.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/utils/date_utils.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';

class HourlyForecastScreen extends ConsumerStatefulWidget {
  final double lat;
  final double lon;
  final String cityName;

  const HourlyForecastScreen({
    super.key,
    required this.lat,
    required this.lon,
    required this.cityName,
  });

  @override
  ConsumerState<HourlyForecastScreen> createState() => _HourlyForecastScreenState();
}

class _HourlyForecastScreenState extends ConsumerState<HourlyForecastScreen> {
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
    final forecastAsync = ref.watch(forecastProvider(_cachedParams));

    return Scaffold(
      appBar: AppBar(
        title: Text('Hourly Forecast - ${widget.cityName}'),
      ),
      body: forecastAsync.when(
        data: (forecast) {
          if (forecast.list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No forecast data available',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('Please try again later'),
                ],
              ),
            );
          }

          // Get all available forecast items (up to 24)
          // Forecast API returns 3-hour intervals, so we show all available
          final displayData = forecast.list.take(24).toList();

          if (displayData.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No forecast data available',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Forecast data may not be available yet',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: displayData.length,
            itemBuilder: (context, index) {
              final item = displayData[index];
              final dateTime = AppDateUtils.fromUnix(item.dt);
              final now = DateTime.now();
              final isNow = dateTime.difference(now).inHours.abs() < 2; // Within 2 hours
              final icon = item.weather.isNotEmpty ? item.weather[0].icon : null;
              final condition = item.weather.isNotEmpty
                  ? item.weather[0].description
                  : 'N/A';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: isNow ? 4 : 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isNow
                      ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
                      : BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Time
                      SizedBox(
                        width: 80,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isNow ? 'Now' : AppDateUtils.formatTime(dateTime),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: isNow ? FontWeight.bold : FontWeight.normal,
                                color: isNow
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                            if (!isNow)
                              Text(
                                AppDateUtils.formatDate(dateTime),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Weather Icon
                      WeatherIconWidget(
                        conditionCode: icon,
                        size: 50,
                        isDay: dateTime.hour >= 6 && dateTime.hour < 20,
                      ),
                      const SizedBox(width: 16),
                      // Condition
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              condition,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.water_drop, size: 14, color: Colors.blue),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${(item.pop * 100).toInt()}%',
                                      style: Theme.of(context).textTheme.bodySmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.air, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        WeatherUtils.formatWindSpeed(
                                          item.wind.speed,
                                          AppConstants.defaultWindSpeedUnit,
                                        ),
                                        style: Theme.of(context).textTheme.bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Temperature
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            WeatherUtils.formatTemperature(
                              item.main.temp,
                              AppConstants.defaultTemperatureUnit,
                            ),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Feels like ${WeatherUtils.formatTemperature(
                              item.main.feelsLike,
                              AppConstants.defaultTemperatureUnit,
                            )}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Scaffold(
          appBar: AppBar(
            title: Text('Hourly Forecast - ${widget.cityName}'),
          ),
          body: Center(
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
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    error.toString(),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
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
}

