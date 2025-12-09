import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';
import 'package:weathersphere_pro/core/utils/date_utils.dart';

class SunPositionWidget extends StatelessWidget {
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime currentTime;

  const SunPositionWidget({
    super.key,
    required this.sunrise,
    required this.sunset,
    required this.currentTime,
  });

  @override
  Widget build(BuildContext context) {
    final isDay = WeatherUtils.isDayTime(currentTime, sunrise, sunset);
    final sunPosition = WeatherUtils.calculateSunPosition(currentTime, sunrise, sunset);
    
    // Calculate sun angle (0° at sunrise, 180° at sunset)
    final sunAngle = sunPosition * 180;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isDay ? Icons.wb_sunny : Icons.nightlight_round,
                  color: isDay ? Colors.orange : Colors.blue,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Sun Position',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Sun arc visualization
            SizedBox(
              height: 120,
              child: Stack(
                children: [
                  // Arc background
                  CustomPaint(
                    size: Size.infinite,
                    painter: SunArcPainter(
                      sunAngle: sunAngle,
                      isDay: isDay,
                    ),
                  ),
                  // Sun icon
                  Positioned(
                    left: sunPosition * (MediaQuery.of(context).size.width - 80),
                    top: 20 + (sunPosition < 0.5 
                        ? sunPosition * 60 
                        : (1 - sunPosition) * 60),
                    child: Icon(
                      isDay ? Icons.wb_sunny : Icons.nightlight_round,
                      color: isDay ? Colors.orange : Colors.blue,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Sunrise and Sunset times
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeCard(
                  context,
                  Icons.wb_twilight,
                  'Sunrise',
                  AppDateUtils.formatTime(sunrise),
                  Colors.orange,
                ),
                _buildTimeCard(
                  context,
                  Icons.wb_twilight,
                  'Sunset',
                  AppDateUtils.formatTime(sunset),
                  Colors.deepOrange,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Day/Night indicator
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDay 
                    ? Colors.orange.withValues(alpha: 0.1)
                    : Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isDay ? Icons.wb_sunny : Icons.nightlight_round,
                    color: isDay ? Colors.orange : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isDay ? 'Daytime' : 'Nighttime',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDay ? Colors.orange : Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCard(
    BuildContext context,
    IconData icon,
    String label,
    String time,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class SunArcPainter extends CustomPainter {
  final double sunAngle;
  final bool isDay;

  SunArcPainter({
    required this.sunAngle,
    required this.isDay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDay ? Colors.orange.withValues(alpha: 0.3) : Colors.blue.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height;
    final radius = size.width * 0.4;

    // Draw arc from left to right
    path.addArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      -180 * (3.14159 / 180), // Start at left
      180 * (3.14159 / 180), // End at right
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

