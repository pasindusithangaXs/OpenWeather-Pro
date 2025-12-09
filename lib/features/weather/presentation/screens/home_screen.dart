import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/widgets/loading_widget.dart';
import 'package:weathersphere_pro/core/widgets/error_widget.dart';
import 'package:weathersphere_pro/core/widgets/gradient_background.dart';
import 'package:weathersphere_pro/core/widgets/weather_icon_widget.dart';
import 'package:weathersphere_pro/core/widgets/animated_fade_in.dart';
import 'package:weathersphere_pro/core/widgets/animated_slide_in.dart';
import 'package:weathersphere_pro/core/widgets/animated_scale.dart' show AnimatedScaleWidget;
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/utils/date_utils.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';
import 'package:weathersphere_pro/services/location/location_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/search_city_screen.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/city_weather_details_screen.dart';
import 'package:weathersphere_pro/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  double? _lat;
  double? _lon;
  String? _cityName;
  bool _isLoadingLocation = true;
  bool _hasError = false;
  String? _errorMessage;
  Map<String, dynamic>? _cachedWeatherParams;
  
  @override
  void initState() {
    super.initState();
    // Load last known location first for instant display
    _loadLastLocation().then((_) {
      // Then try to get fresh location in background
      _getLocation();
    });
  }
  
  Future<void> _loadLastLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLat = prefs.getDouble('last_lat');
      final savedLon = prefs.getDouble('last_lon');
      final savedCity = prefs.getString('last_city');
      
      if (savedLat != null && savedLon != null && mounted) {
        setState(() {
          _lat = savedLat;
          _lon = savedLon;
          _cityName = savedCity;
          _isLoadingLocation = false;
          // Initialize cached params immediately
          _cachedWeatherParams = {
            'lat': _lat,
            'lon': _lon,
            'cityName': _cityName,
          };
        });
      } else if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }
  
  Future<void> _getLocation() async {
    try {
      final locationService = LocationService();
      
      // Try to get last known position first (faster)
      final lastPosition = await locationService.getLastKnownPosition();
      if (lastPosition != null && mounted) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('last_lat', lastPosition.latitude);
        await prefs.setDouble('last_lon', lastPosition.longitude);
        
        // Check if location actually changed
        final locationChanged = (_lat != lastPosition.latitude || _lon != lastPosition.longitude);
        
        setState(() {
          _lat = lastPosition.latitude;
          _lon = lastPosition.longitude;
          // Update cached params
          _cachedWeatherParams = {
            'lat': _lat,
            'lon': _lon,
            'cityName': _cityName,
          };
        });
        
        // Invalidate providers to force refresh with new location
        if (locationChanged && _cachedWeatherParams != null) {
          ref.invalidate(currentWeatherProvider(_cachedWeatherParams!));
          ref.invalidate(forecastProvider(_cachedWeatherParams!));
        }
      }
      
      // Then try to get fresh position (may take longer)
      final position = await locationService.getCurrentPosition();
      
      if (mounted) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('last_lat', position.latitude);
        await prefs.setDouble('last_lon', position.longitude);
        
        // Check if location actually changed
        final locationChanged = (_lat != position.latitude || _lon != position.longitude);
        
        setState(() {
          _lat = position.latitude;
          _lon = position.longitude;
          // Update cached params
          _cachedWeatherParams = {
            'lat': _lat,
            'lon': _lon,
            'cityName': _cityName,
          };
        });
        
        // Invalidate providers to force refresh with new location
        if (locationChanged && _cachedWeatherParams != null) {
          ref.invalidate(currentWeatherProvider(_cachedWeatherParams!));
          ref.invalidate(forecastProvider(_cachedWeatherParams!));
        }
      }
    } catch (e) {
      // Handle permission errors
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _hasError = true;
          _errorMessage = e.toString();
        });
        
        // Only show error if we don't have any location
        if (_lat == null || _lon == null) {
          // Error will be shown in the UI
        }
      }
    }
  }
  
  Future<void> _refreshWeather() async {
    await _getLocation();
    if (_cachedWeatherParams != null) {
      ref.invalidate(currentWeatherProvider(_cachedWeatherParams!));
      ref.invalidate(forecastProvider(_cachedWeatherParams!));
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoadingLocation) {
      return const Scaffold(
        body: LoadingWidget(message: 'Getting your location...'),
      );
    }
    
    if (_lat == null || _lon == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('WeatherSphere Pro'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: GradientBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_off,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Location Access Required',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage != null && _errorMessage!.contains('denied')
                        ? 'Please grant location permissions to get weather for your current location.\n\nYou can also search for a city manually.'
                        : 'We need your location to show you the weather.\n\nYou can grant permissions or search for a city.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          setState(() {
                            _isLoadingLocation = true;
                            _hasError = false;
                            _errorMessage = null;
                          });
                          await _getLocation();
                        },
                        icon: const Icon(Icons.location_on),
                        label: const Text('Grant Permission'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SearchCityScreen(),
                            ),
                          ).then((selectedCity) {
                            if (selectedCity != null && mounted) {
                              setState(() {
                                _lat = selectedCity['lat'];
                                _lon = selectedCity['lon'];
                                _cityName = selectedCity['name'];
                                _cachedWeatherParams = {
                                  'lat': _lat,
                                  'lon': _lon,
                                  'cityName': _cityName,
                                };
                                _isLoadingLocation = false;
                                _hasError = false;
                                _errorMessage = null;
                              });
                            }
                          });
                        },
                        icon: const Icon(Icons.search),
                        label: const Text('Search City'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          side: const BorderSide(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  if (_errorMessage != null && _errorMessage!.contains('permanently'))
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: TextButton(
                        onPressed: () async {
                          // Open app settings
                          try {
                            await Geolocator.openAppSettings();
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Could not open settings: $e'),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Open App Settings',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    
    // Ensure cached params exist
    if (_cachedWeatherParams == null) {
      _cachedWeatherParams = {
        'lat': _lat,
        'lon': _lon,
        'cityName': _cityName,
      };
    } else {
      // Only update if location actually changed (to prevent infinite rebuilds)
      final latChanged = _cachedWeatherParams!['lat'] != _lat;
      final lonChanged = _cachedWeatherParams!['lon'] != _lon;
      final cityChanged = _cachedWeatherParams!['cityName'] != _cityName;
      
      if (latChanged || lonChanged || cityChanged) {
        _cachedWeatherParams = {
          'lat': _lat,
          'lon': _lon,
          'cityName': _cityName,
        };
      }
    }
    
    final weatherAsync = ref.watch(currentWeatherProvider(_cachedWeatherParams!));
    
    return Scaffold(
      body: weatherAsync.when(
        data: (weather) {
          // Update city name from weather response if available
          if (weather.name.isNotEmpty && weather.name != _cityName) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _cityName = weather.name;
                  // Update cached params with city name
                  if (_cachedWeatherParams != null) {
                    _cachedWeatherParams = {
                      'lat': _lat,
                      'lon': _lon,
                      'cityName': weather.name,
                    };
                  }
                });
                // Save city name to preferences
                SharedPreferences.getInstance().then((prefs) {
                  prefs.setString('last_city', weather.name);
                });
              }
            });
          }
          
          // Reset error state on successful load
          if (_hasError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _hasError = false;
                  _errorMessage = null;
                });
              }
            });
          }
          
          final weatherType = WeatherUtils.getWeatherIconType(
            weather.weather.isNotEmpty ? weather.weather[0].icon : null,
          );
          
          return GradientBackground(
            weatherType: weatherType,
            child: RefreshIndicator(
              onRefresh: _refreshWeather,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(weather.name),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedFadeIn(
                            delay: 0.1,
                            child: AnimatedSlideIn(
                              delay: 0.1,
                              child: _buildCurrentWeather(weather, _cityName),
                            ),
                          ),
                          const SizedBox(height: 24),
                          AnimatedFadeIn(
                            delay: 0.2,
                            child: AnimatedSlideIn(
                              delay: 0.2,
                              beginOffset: const Offset(0.2, 0),
                              child: _buildQuickActions(context),
                            ),
                          ),
                          const SizedBox(height: 24),
                          AnimatedFadeIn(
                            delay: 0.3,
                            child: AnimatedSlideIn(
                              delay: 0.3,
                              beginOffset: const Offset(-0.2, 0),
                              child: _buildMoreActions(context),
                            ),
                          ),
                          const SizedBox(height: 24),
                          AnimatedFadeIn(
                            delay: 0.4,
                            child: AnimatedSlideIn(
                              delay: 0.4,
                              child: _buildForecastPreview(_cachedWeatherParams!),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (error, stack) {
          if (!_hasError) {
            _hasError = true;
            _errorMessage = error.toString();
          }
          return ErrorDisplayWidget(
            message: _errorMessage ?? error.toString(),
            onRetry: () {
              setState(() {
                _hasError = false;
                _errorMessage = null;
              });
              // Invalidate to force rebuild with fresh data
              ref.invalidate(currentWeatherProvider(_cachedWeatherParams!));
            },
          );
        },
      ),
      floatingActionButton: AnimatedScaleWidget(
        delay: 0.5,
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const SearchCityScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 1.0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                    )),
                    child: child,
                  );
                },
                transitionDuration: const Duration(milliseconds: 300),
              ),
            ).then((selectedCity) {
              if (selectedCity != null) {
                setState(() {
                  _lat = selectedCity['lat'];
                  _lon = selectedCity['lon'];
                  _cityName = selectedCity['name'];
                  _cachedWeatherParams = null; // Reset cache to force new request
                });
              }
            });
          },
          icon: const Icon(Icons.search),
          label: const Text('Search City'),
        ),
      ),
    );
  }
  
  Widget _buildAppBar(String cityName) {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          cityName,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.white 
                : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      actions: [
        IconButton(
          icon: Icon(
            Icons.favorite_border, 
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.white 
                : Colors.black87,
          ),
          tooltip: 'Favorites',
          onPressed: () {
            Navigator.pushNamed(context, '/favorites');
          },
        ),
        IconButton(
          icon: Icon(
            Icons.settings, 
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.white 
                : Colors.black87,
          ),
          tooltip: 'Settings',
          onPressed: () {
            Navigator.pushNamed(context, '/settings');
          },
        ),
      ],
    );
  }
  
  Widget _buildCurrentWeather(dynamic weather, String? cityName) {
    final temp = WeatherUtils.formatTemperature(
      weather.main.temp,
      AppConstants.defaultTemperatureUnit,
    );
    final condition = weather.weather.isNotEmpty
        ? weather.weather[0].description
        : 'N/A';
    final icon = weather.weather.isNotEmpty ? weather.weather[0].icon : null;
    final currentTime = DateTime.now();
    final sunrise = AppDateUtils.fromUnix(weather.sys.sunrise);
    final sunset = AppDateUtils.fromUnix(weather.sys.sunset);
    final isDay = WeatherUtils.isDayTime(currentTime, sunrise, sunset);
    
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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            // Location with pin icon
            if (cityName != null && cityName.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    cityName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
            // Large Weather Icon/Animation Container
            AnimatedScaleWidget(
              delay: 0.2,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                ),
                child: Center(
                  child: WeatherIconWidget(
                    conditionCode: icon,
                    size: 180,
                    isDay: isDay,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Temperature
            AnimatedFadeIn(
              delay: 0.3,
              child: Text(
                temp,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            // Condition
            AnimatedFadeIn(
              delay: 0.4,
              child: Text(
                condition.toUpperCase(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            // Bottom Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: AnimatedFadeIn(
                    delay: 0.5,
                    child: _buildWeatherDetail(
                      Icons.thermostat,
                      'Feels like',
                      WeatherUtils.formatTemperature(
                        weather.main.feelsLike,
                        AppConstants.defaultTemperatureUnit,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedFadeIn(
                    delay: 0.6,
                    child: _buildWeatherDetail(
                      Icons.water_drop,
                      'Humidity',
                      '${weather.main.humidity}%',
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedFadeIn(
                    delay: 0.7,
                    child: _buildWeatherDetail(
                      Icons.air,
                      'Wind',
                      WeatherUtils.formatWindSpeed(
                        weather.wind.speed,
                        AppConstants.defaultWindSpeedUnit,
                      ),
                    ),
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
  
  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 28,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.black54,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionCard(
          context,
          Icons.calendar_today,
          '5-Day Forecast',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CityWeatherDetailsScreen(
                  lat: _lat!,
                  lon: _lon!,
                  cityName: _cityName ?? 'Current Location',
                ),
              ),
            );
          },
        ),
        _buildActionCard(
          context,
          Icons.air,
          'Air Quality',
          () {
            if (_lat != null && _lon != null) {
              Navigator.pushNamed(
                context,
                '/aqi',
                arguments: {'lat': _lat!, 'lon': _lon!},
              );
            }
          },
        ),
        _buildActionCard(
          context,
          Icons.flight_takeoff,
          'Travel',
          () {
            Navigator.pushNamed(context, '/travel');
          },
        ),
      ],
    );
  }
  
  Widget _buildMoreActions(BuildContext context) {
    return Card(
      color: Colors.white.withValues(alpha: 0.9),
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
                'More Features',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.black87,
                ),
              ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.2,
              children: [
                _buildFeatureCard(
                  context,
                  Icons.history,
                  'History',
                  () => Navigator.pushNamed(context, '/history'),
                ),
                _buildFeatureCard(
                  context,
                  Icons.notifications_active,
                  'Alerts',
                  () => Navigator.pushNamed(context, '/alerts'),
                ),
                _buildFeatureCard(
                  context,
                  Icons.smart_toy,
                  'Assistant',
                  () => Navigator.pushNamed(context, '/assistant'),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
  
  Widget _buildFeatureCard(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return AnimatedScaleWidget(
      beginScale: 0.95,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildActionCard(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: AnimatedScaleWidget(
        beginScale: 0.9,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 28,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildForecastPreview(Map<String, dynamic> params) {
    final forecastAsync = ref.watch(forecastProvider(params));
    
    return forecastAsync.when(
      data: (forecast) {
        if (forecast.list.isEmpty) {
          return Card(
            color: Colors.white.withValues(alpha: 0.9),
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
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        
        // Show next 5 forecast items
        final nextForecasts = forecast.list.take(5).toList();
        
        return Card(
          color: Colors.white.withValues(alpha: 0.9),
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
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      '5-Day Forecast',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...nextForecasts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final dateTime = AppDateUtils.fromUnix(item.dt);
                  final isDay = WeatherUtils.isDayTime(
                    dateTime,
                    AppDateUtils.fromUnix(item.sys.sunrise),
                    AppDateUtils.fromUnix(item.sys.sunset),
                  );
                  
                  return AnimatedFadeIn(
                    delay: 0.5 + (index * 0.1),
                    child: AnimatedSlideIn(
                      delay: 0.5 + (index * 0.1),
                      beginOffset: const Offset(0.2, 0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                width: 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                // Weather Icon Container
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: WeatherIconWidget(
                                    conditionCode: item.weather.isNotEmpty
                                        ? item.weather[0].icon
                                        : null,
                                    size: 48,
                                    isDay: isDay,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Date, Time, and Condition
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Date Row
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today,
                                            size: 14,
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              AppDateUtils.getRelativeTime(dateTime),
                                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      // Time Row
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time,
                                            size: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            AppDateUtils.formatTime(dateTime),
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      // Condition with icon
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.wb_cloudy,
                                            size: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              item.weather.isNotEmpty
                                                  ? item.weather[0].description
                                                  : 'N/A',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Colors.grey.shade700,
                                                fontSize: 11,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Temperature and Details
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Temperature
                                    Text(
                                      WeatherUtils.formatTemperature(
                                        item.main.temp,
                                        AppConstants.defaultTemperatureUnit,
                                      ),
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.primary,
                                        fontSize: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    // Weather Details Icons Row
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Rain Chance
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.water_drop, size: 11, color: Colors.blue.shade700),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${(item.pop * 100).toInt()}%',
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: Colors.blue.shade700,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 9,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        // Wind Speed
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.air, size: 11, color: Colors.grey.shade700),
                                              const SizedBox(width: 2),
                                              Text(
                                                WeatherUtils.formatWindSpeed(
                                                  item.wind.speed,
                                                  AppConstants.defaultWindSpeedUnit,
                                                ).split(' ').first,
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: Colors.grey.shade700,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 9,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
        color: Colors.white.withValues(alpha: 0.9),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 32),
              const SizedBox(height: 8),
              Text(
                'Error loading forecast',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

