import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';

class GradientBackground extends StatelessWidget {
  final String? weatherType;
  final Widget child;
  final List<Color>? customColors;
  
  const GradientBackground({
    super.key,
    this.weatherType,
    required this.child,
    this.customColors,
  });
  
  // Default dark blue gradient theme
  static const List<Color> defaultGradient = [
    Color(0xFF1A237E), // Deep indigo
    Color(0xFF283593), // Indigo
    Color(0xFF3949AB), // Indigo light
  ];
  
  @override
  Widget build(BuildContext context) {
    List<Color> colors;
    
    if (customColors != null) {
      colors = customColors!;
    } else if (weatherType != null) {
      colors = WeatherUtils.getWeatherGradient(weatherType!);
    } else {
      colors = defaultGradient;
    }
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: child,
    );
  }
}

