import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';

class WindDirectionCompass extends StatefulWidget {
  final double windDirection; // Wind direction in degrees (0-360)
  final double windSpeed; // Wind speed for display
  final String windSpeedUnit;
  final double size;

  const WindDirectionCompass({
    super.key,
    required this.windDirection,
    required this.windSpeed,
    this.windSpeedUnit = 'km/h',
    this.size = 200,
  });

  @override
  State<WindDirectionCompass> createState() => _WindDirectionCompassState();
}

class _WindDirectionCompassState extends State<WindDirectionCompass>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  double _previousDirection = 0;

  @override
  void initState() {
    super.initState();
    _previousDirection = widget.windDirection;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: _previousDirection,
      end: widget.windDirection,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(WindDirectionCompass oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.windDirection != widget.windDirection) {
      _previousDirection = _rotationAnimation.value;
      _rotationAnimation = Tween<double>(
        begin: _previousDirection,
        end: widget.windDirection,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.air, color: Theme.of(context).colorScheme.primary, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Wind Direction',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Compass
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: AnimatedBuilder(
                animation: _rotationAnimation,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Compass background circle
                      Container(
                        width: widget.size,
                        height: widget.size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                            width: 2,
                          ),
                          gradient: RadialGradient(
                            colors: [
                              Theme.of(context).colorScheme.surface,
                              Theme.of(context).colorScheme.surfaceContainerHighest,
                            ],
                          ),
                        ),
                      ),
                      // Compass rose (N, E, S, W markers)
                      ..._buildCompassRose(),
                      // Wind direction needle
                      Transform.rotate(
                        angle: (_rotationAnimation.value * 3.14159) / 180,
                        child: CustomPaint(
                          size: Size(widget.size, widget.size),
                          painter: WindNeedlePainter(),
                        ),
                      ),
                      // Center point
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.primary,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // Wind information
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.navigation,
                      color: Theme.of(context).colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      WeatherUtils.getWindDirection(widget.windDirection),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.windDirection.toStringAsFixed(0)}°',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.speed, size: 20, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.windSpeed.toStringAsFixed(1)} ${widget.windSpeedUnit}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCompassRose() {
    final directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final widgets = <Widget>[];

    for (int i = 0; i < 8; i++) {
      // Convert to radians: 0° = North (top), clockwise
      // In Flutter, 0° should point up (north), so we start from -90° (or 270°)
      final degrees = (i * 45.0);
      final angle = (degrees - 90) * (math.pi / 180); // -90° to align North at top
      final isCardinal = i % 2 == 0; // N, E, S, W are cardinal directions
      final distance = isCardinal ? widget.size * 0.35 : widget.size * 0.30;

      // Calculate position from center
      final x = math.cos(angle) * distance;
      final y = math.sin(angle) * distance;
      
      widgets.add(
        Transform.translate(
          offset: Offset(
            x, // x offset from center
            -y, // Negative y because Flutter's y increases downward
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Mark line pointing outward
              Container(
                width: isCardinal ? 3 : 2,
                height: isCardinal ? 12 : 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(height: 4),
              // Direction label
              Text(
                directions[i],
                style: TextStyle(
                  fontSize: isCardinal ? 14 : 10,
                  fontWeight: isCardinal ? FontWeight.bold : FontWeight.normal,
                  color: Theme.of(context).colorScheme.primary,
                  height: 1.0,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return widgets;
  }
}

class WindNeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final needleLength = size.width * 0.35;

    // Draw arrow pointing up (will be rotated by Transform.rotate)
    final path = Path();
    
    // Arrow point (top)
    path.moveTo(center.dx, center.dy - needleLength);
    path.lineTo(center.dx - 8, center.dy - needleLength + 20);
    path.lineTo(center.dx, center.dy - needleLength + 15);
    path.lineTo(center.dx + 8, center.dy - needleLength + 20);
    path.close();

    // Arrow tail (bottom)
    path.moveTo(center.dx - 4, center.dy);
    path.lineTo(center.dx + 4, center.dy);
    path.lineTo(center.dx + 2, center.dy + needleLength * 0.3);
    path.lineTo(center.dx - 2, center.dy + needleLength * 0.3);
    path.close();

    canvas.drawPath(path, paint);

    // Add a small circle at the base
    canvas.drawCircle(center, 6, Paint()..color = Colors.red.shade700);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


