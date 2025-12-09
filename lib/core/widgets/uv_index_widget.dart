import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';

class UVIndexWidget extends StatelessWidget {
  final int uvIndex;
  final double? width;
  final double? height;

  const UVIndexWidget({
    super.key,
    required this.uvIndex,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final level = WeatherUtils.getUVIndexLevel(uvIndex);
    final color = WeatherUtils.getUVIndexColor(uvIndex);
    final percentage = (uvIndex / 11).clamp(0.0, 1.0); // UV index max is 11

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.wb_sunny, color: color, size: 24),
              const SizedBox(width: 8),
              Text(
                'UV Index',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // UV Index Value
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$uvIndex',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  level,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Color Bar
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4CAF50), // Low (0-2)
                      const Color(0xFFFFEB3B), // Moderate (3-5)
                      const Color(0xFFFF9800), // High (6-7)
                      const Color(0xFFF44336), // Very High (8-10)
                      const Color(0xFF9C27B0), // Extreme (11+)
                    ],
                    stops: const [0.0, 0.18, 0.45, 0.73, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: percentage * (width ?? 200 - 32),
                child: Container(
                  width: 3,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Scale labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0', style: Theme.of(context).textTheme.bodySmall),
              Text('11+', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          // Recommendation
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getRecommendationIcon(uvIndex),
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getRecommendation(uvIndex),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getRecommendationIcon(int uvIndex) {
    if (uvIndex <= 2) return Icons.check_circle;
    if (uvIndex <= 5) return Icons.info;
    if (uvIndex <= 7) return Icons.warning;
    return Icons.error;
  }

  String _getRecommendation(int uvIndex) {
    if (uvIndex <= 2) {
      return 'Low risk. Safe to be outside.';
    } else if (uvIndex <= 5) {
      return 'Moderate risk. Seek shade during midday.';
    } else if (uvIndex <= 7) {
      return 'High risk. Protection required.';
    } else if (uvIndex <= 10) {
      return 'Very high risk. Extra protection needed.';
    } else {
      return 'Extreme risk. Avoid sun exposure.';
    }
  }
}

