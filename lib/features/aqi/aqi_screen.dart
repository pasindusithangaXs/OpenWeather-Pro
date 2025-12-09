import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:weathersphere_pro/core/widgets/loading_widget.dart';
import 'package:weathersphere_pro/core/widgets/error_widget.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';

class AQIScreen extends ConsumerStatefulWidget {
  final double lat;
  final double lon;
  
  const AQIScreen({
    super.key,
    required this.lat,
    required this.lon,
  });
  
  @override
  ConsumerState<AQIScreen> createState() => _AQIScreenState();
}

class _AQIScreenState extends ConsumerState<AQIScreen> {
  late final Map<String, double> _cachedParams;
  
  @override
  void initState() {
    super.initState();
    // Cache params once in initState to prevent recreation on every build
    _cachedParams = {
      'lat': widget.lat,
      'lon': widget.lon,
    };
  }
  
  @override
  Widget build(BuildContext context) {
    final aqiAsync = ref.watch(airQualityProvider(_cachedParams));
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Air Quality Index'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Container(
        color: Colors.white,
        child: aqiAsync.when(
        data: (aqi) {
          if (aqi.list.isEmpty) {
            return const Center(child: Text('No AQI data available'));
          }
          
          final aqiData = aqi.list[0];
          final aqiValue = aqiData.main.aqi;
          final components = aqiData.components;
          
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(airQualityProvider(_cachedParams));
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAQICard(context, aqiValue),
                  const SizedBox(height: 16),
                  _buildComponentsCard(context, components),
                  const SizedBox(height: 16),
                  _buildHealthRecommendationCard(context, aqiValue),
                ],
              ),
            ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.refresh(airQualityProvider(_cachedParams)),
        ),
        ),
      ),
    );
  }
  
  Widget _buildAQICard(BuildContext context, int aqi) {
    final color = WeatherUtils.getAQIColor(aqi);
    final category = WeatherUtils.getAQICategory(aqi);
    
    // Clamp AQI to 300 for gauge display (max 500 in reality)
    final displayAqi = aqi > 300 ? 300.0 : aqi.toDouble();
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Air Quality Index',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Circular Gauge
            SizedBox(
              height: 220,
              child: SfRadialGauge(
                axes: <RadialAxis>[
                  RadialAxis(
                    minimum: 0,
                    maximum: 300,
                    showLabels: true,
                    showTicks: false,
                    startAngle: 180,
                    endAngle: 0,
                    radiusFactor: 0.85,
                    axisLineStyle: AxisLineStyle(
                      thickness: 0.15,
                      thicknessUnit: GaugeSizeUnit.factor,
                      color: Colors.grey.shade200,
                    ),
                    ranges: <GaugeRange>[
                      GaugeRange(
                        startValue: 0,
                        endValue: 50,
                        color: const Color(0xFF4CAF50),
                        startWidth: 0.15,
                        endWidth: 0.15,
                      ),
                      GaugeRange(
                        startValue: 50,
                        endValue: 100,
                        color: const Color(0xFFFFEB3B),
                        startWidth: 0.15,
                        endWidth: 0.15,
                      ),
                      GaugeRange(
                        startValue: 100,
                        endValue: 150,
                        color: const Color(0xFFFF9800),
                        startWidth: 0.15,
                        endWidth: 0.15,
                      ),
                      GaugeRange(
                        startValue: 150,
                        endValue: 200,
                        color: const Color(0xFFF44336),
                        startWidth: 0.15,
                        endWidth: 0.15,
                      ),
                      GaugeRange(
                        startValue: 200,
                        endValue: 300,
                        color: const Color(0xFF9C27B0),
                        startWidth: 0.15,
                        endWidth: 0.15,
                      ),
                    ],
                    pointers: <GaugePointer>[
                      NeedlePointer(
                        value: displayAqi,
                        enableAnimation: true,
                        animationDuration: 1000,
                        needleColor: color,
                        needleStartWidth: 1,
                        needleEndWidth: 3,
                        needleLength: 0.7,
                        knobStyle: KnobStyle(
                          knobRadius: 0.08,
                          color: color,
                          borderColor: Colors.white,
                          borderWidth: 0.02,
                        ),
                      ),
                    ],
                    annotations: <GaugeAnnotation>[
                      GaugeAnnotation(
                        widget: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$aqi',
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 56,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'AQI',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        angle: 90,
                        positionFactor: 0.5,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Scale labels
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildScaleLabel(context, '0', 'Good', const Color(0xFF4CAF50)),
                _buildScaleLabel(context, '50', 'Moderate', const Color(0xFFFFEB3B)),
                _buildScaleLabel(context, '100', 'Unhealthy', const Color(0xFFFF9800)),
                _buildScaleLabel(context, '150', 'Very Unhealthy', const Color(0xFFF44336)),
                _buildScaleLabel(context, '200+', 'Hazardous', const Color(0xFF9C27B0)),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildScaleLabel(BuildContext context, String value, String label, Color color) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black54,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildComponentsCard(BuildContext context, dynamic components) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pollutants',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildComponentRow(context, 'PM2.5', '${components.pm2_5.toStringAsFixed(1)} μg/m³'),
            _buildComponentRow(context, 'PM10', '${components.pm10.toStringAsFixed(1)} μg/m³'),
            _buildComponentRow(context, 'O₃', '${components.o3.toStringAsFixed(1)} μg/m³'),
            _buildComponentRow(context, 'NO₂', '${components.no2.toStringAsFixed(1)} μg/m³'),
            _buildComponentRow(context, 'SO₂', '${components.so2.toStringAsFixed(1)} μg/m³'),
            _buildComponentRow(context, 'CO', '${components.co.toStringAsFixed(1)} μg/m³'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildComponentRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHealthRecommendationCard(BuildContext context, int aqi) {
    String recommendation;
    Color color;
    
    if (aqi <= 50) {
      recommendation = 'Air quality is good. Safe for everyone to be outdoors.';
      color = Colors.green;
    } else if (aqi <= 100) {
      recommendation = 'Air quality is acceptable. Sensitive individuals may experience minor symptoms.';
      color = Colors.yellow;
    } else if (aqi <= 150) {
      recommendation = 'Sensitive groups should reduce outdoor activities.';
      color = Colors.orange;
    } else if (aqi <= 200) {
      recommendation = 'Everyone should avoid prolonged outdoor activities.';
      color = Colors.red;
    } else {
      recommendation = 'Avoid all outdoor activities. Stay indoors with windows closed.';
      color = Colors.purple;
    }
    
    return Card(
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.health_and_safety, color: color),
                const SizedBox(width: 8),
                Text(
                  'Health Recommendation',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              recommendation,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

