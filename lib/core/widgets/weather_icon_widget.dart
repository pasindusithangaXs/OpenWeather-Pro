import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/utils/weather_utils.dart';

class WeatherIconWidget extends StatelessWidget {
  final String? conditionCode;
  final double size;
  final bool isDay;
  
  const WeatherIconWidget({
    super.key,
    required this.conditionCode,
    this.size = 100,
    this.isDay = true,
  });
  
  @override
  Widget build(BuildContext context) {
    if (conditionCode == null || conditionCode!.isEmpty) {
      return _getWeatherIcon('sunny', isDay);
    }
    
    // Determine icon type based on condition code and time of day
    String iconType = WeatherUtils.getWeatherIconType(conditionCode);
    
    // Override for night time if it's a day icon and isDay is false
    if (!isDay && conditionCode != null) {
      if (conditionCode!.startsWith('01')) {
        // Clear sky at night
        iconType = 'night';
      } else if (conditionCode!.startsWith('02') || 
                 conditionCode!.startsWith('03') || 
                 conditionCode!.startsWith('04')) {
        // Clouds at night - still use cloudy
        iconType = 'cloudy';
      }
    }
    
    return _getWeatherIcon(iconType, isDay);
  }
  
  Widget _getWeatherIcon(String iconType, bool isDayTime) {
    IconData iconData;
    Color iconColor;
    Gradient? gradient;
    
    switch (iconType) {
      case 'sunny':
        iconData = Icons.wb_sunny;
        iconColor = Colors.orange;
        gradient = LinearGradient(
          colors: [Colors.orange.shade300, Colors.orange.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      case 'cloudy':
        iconData = Icons.cloud;
        iconColor = Colors.grey.shade600;
        gradient = LinearGradient(
          colors: [Colors.grey.shade400, Colors.grey.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      case 'rainy':
        iconData = Icons.grain;
        iconColor = Colors.blue.shade700;
        gradient = LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      case 'thunder':
        iconData = Icons.flash_on;
        iconColor = Colors.amber.shade700;
        gradient = LinearGradient(
          colors: [Colors.amber.shade400, Colors.orange.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      case 'snow':
        iconData = Icons.ac_unit;
        iconColor = Colors.lightBlue.shade300;
        gradient = LinearGradient(
          colors: [Colors.lightBlue.shade200, Colors.blue.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      case 'night':
        iconData = Icons.nightlight_round;
        iconColor = Colors.indigo.shade700;
        gradient = LinearGradient(
          colors: [Colors.indigo.shade400, Colors.indigo.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      default:
        iconData = Icons.wb_sunny;
        iconColor = Colors.orange;
        gradient = LinearGradient(
          colors: [Colors.orange.shade300, Colors.orange.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(
        iconData,
        size: size * 0.6,
        color: Colors.white,
      ),
    );
  }
}

