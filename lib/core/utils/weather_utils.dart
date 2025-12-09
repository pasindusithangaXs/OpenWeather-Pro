import 'dart:math';
import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/constants/weather_constants.dart';

class WeatherUtils {
  // Convert Kelvin to Celsius
  static double kelvinToCelsius(double kelvin) {
    return kelvin - 273.15;
  }
  
  // Convert Kelvin to Fahrenheit
  static double kelvinToFahrenheit(double kelvin) {
    return (kelvin - 273.15) * 9/5 + 32;
  }
  
  // Convert temperature based on unit
  static double convertTemperature(double kelvin, String unit) {
    switch (unit.toLowerCase()) {
      case 'fahrenheit':
      case 'f':
        return kelvinToFahrenheit(kelvin);
      case 'celsius':
      case 'c':
      default:
        return kelvinToCelsius(kelvin);
    }
  }
  
  // Format temperature with unit
  // Note: API returns Celsius when units=metric, so we don't need Kelvin conversion
  static String formatTemperature(double temperature, String unit) {
    // API already returns in Celsius when units=metric is used
    // Only convert if we need Fahrenheit
    double temp = temperature;
    if (unit.toLowerCase() == 'fahrenheit' || unit.toLowerCase() == 'f') {
      // Convert from Celsius to Fahrenheit
      temp = (temperature * 9/5) + 32;
    }
    final symbol = unit.toLowerCase() == 'fahrenheit' || unit.toLowerCase() == 'f' ? '°F' : '°C';
    return '${temp.round()}$symbol';
  }
  
  // Get wind direction from degrees
  static String getWindDirection(double degrees) {
    final index = ((degrees + 11.25) / 22.5).floor() % 16;
    return WeatherConstants.windDirections[index];
  }
  
  // Get weather icon type from condition code
  static String getWeatherIconType(String? conditionCode) {
    if (conditionCode == null) return 'sunny';
    return WeatherConstants.weatherIcons[conditionCode] ?? 'sunny';
  }
  
  // Get weather gradient colors
  static List<Color> getWeatherGradient(String weatherType) {
    final colors = WeatherConstants.weatherGradients[weatherType] ?? 
                   WeatherConstants.weatherGradients['sunny']!;
    return colors.map((color) => Color(color)).toList();
  }
  
  // Convert meters per second to km/h
  static double msToKmh(double ms) {
    return ms * 3.6;
  }
  
  // Convert meters per second to mph
  static double msToMph(double ms) {
    return ms * 2.237;
  }
  
  // Format wind speed
  static String formatWindSpeed(double ms, String unit) {
    double speed;
    String symbol;
    if (unit.toLowerCase() == 'mph') {
      speed = msToMph(ms);
      symbol = 'mph';
    } else {
      speed = msToKmh(ms);
      symbol = 'km/h';
    }
    return '${speed.toStringAsFixed(1)} $symbol';
  }
  
  // Convert hPa to inHg
  static double hpaToInHg(double hpa) {
    return hpa * 0.02953;
  }
  
  // Format pressure
  static String formatPressure(double hpa, String unit) {
    if (unit.toLowerCase() == 'inhg') {
      return '${hpaToInHg(hpa).toStringAsFixed(2)} inHg';
    }
    return '${hpa.toStringAsFixed(0)} hPa';
  }
  
  // Get AQI color
  static Color getAQIColor(int aqi) {
    if (aqi <= 50) return const Color(0xFF4CAF50);
    if (aqi <= 100) return const Color(0xFFFFEB3B);
    if (aqi <= 150) return const Color(0xFFFF9800);
    if (aqi <= 200) return const Color(0xFFF44336);
    if (aqi <= 300) return const Color(0xFF9C27B0);
    return const Color(0xFF795548);
  }
  
  // Get AQI category
  static String getAQICategory(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy for Sensitive Groups';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }
  
  // Get UV index level
  static String getUVIndexLevel(int uvIndex) {
    if (uvIndex <= 2) return 'Low';
    if (uvIndex <= 5) return 'Moderate';
    if (uvIndex <= 7) return 'High';
    if (uvIndex <= 10) return 'Very High';
    return 'Extreme';
  }
  
  // Get UV index color
  static Color getUVIndexColor(int uvIndex) {
    if (uvIndex <= 2) return const Color(0xFF4CAF50);
    if (uvIndex <= 5) return const Color(0xFFFFEB3B);
    if (uvIndex <= 7) return const Color(0xFFFF9800);
    if (uvIndex <= 10) return const Color(0xFFF44336);
    return const Color(0xFF9C27B0);
  }
  
  // Check if it's day time
  static bool isDayTime(DateTime currentTime, DateTime sunrise, DateTime sunset) {
    return currentTime.isAfter(sunrise) && currentTime.isBefore(sunset);
  }
  
  // Calculate sun position (0.0 to 1.0)
  static double calculateSunPosition(DateTime currentTime, DateTime sunrise, DateTime sunset) {
    if (currentTime.isBefore(sunrise)) return 0.0;
    if (currentTime.isAfter(sunset)) return 1.0;
    
    final totalDuration = sunset.difference(sunrise).inMinutes;
    final currentDuration = currentTime.difference(sunrise).inMinutes;
    return (currentDuration / totalDuration).clamp(0.0, 1.0);
  }
  
  // Get clothing recommendation
  static List<String> getClothingRecommendations({
    required double temperature,
    required double rainChance,
    required double windSpeed,
    required int uvIndex,
    required String weatherCondition,
    String? weatherIcon,
    bool isRainIcon = false,
  }) {
    final recommendations = <String>[];
    final conditionLower = weatherCondition.toLowerCase();
    
    // Check for rain/snow conditions first (priority)
    // Check multiple sources: icon code, condition text, and rain chance
    final isRaining = isRainIcon ||
                      conditionLower.contains('rain') || 
                      conditionLower.contains('drizzle') || 
                      conditionLower.contains('shower') ||
                      (weatherIcon != null && (weatherIcon.startsWith('09') || weatherIcon.startsWith('10'))) ||
                      rainChance > 15; // Lower threshold to 15%
    
    final isSnowing = conditionLower.contains('snow') ||
                      (weatherIcon != null && weatherIcon.startsWith('13'));
    
    // If raining or snowing, prioritize weather-appropriate clothing
    if (isSnowing) {
      recommendations.add(WeatherConstants.clothingRecommendations['snowy']!);
      // Add temperature-appropriate base layer (but not light clothing)
      if (temperature < 0) {
        recommendations.add(WeatherConstants.clothingRecommendations['cold']!);
      } else if (temperature < 10) {
        recommendations.add(WeatherConstants.clothingRecommendations['cold']!);
      } else if (temperature < 20) {
        recommendations.add(WeatherConstants.clothingRecommendations['moderate']!);
      }
      // Don't add warm/hot clothing when snowing
    } else if (isRaining) {
      // Rain takes priority - always recommend rain gear FIRST
      recommendations.add(WeatherConstants.clothingRecommendations['rainy']!);
      // Then add temperature-appropriate clothing (but NOT light clothing when raining)
      if (temperature < 0) {
        recommendations.add(WeatherConstants.clothingRecommendations['cold']!);
      } else if (temperature < 10) {
        recommendations.add(WeatherConstants.clothingRecommendations['cold']!);
      } else if (temperature < 20) {
        recommendations.add(WeatherConstants.clothingRecommendations['moderate']!);
      } else if (temperature < 25) {
        // For warm temperatures while raining, suggest moderate clothing instead of light
        recommendations.add(WeatherConstants.clothingRecommendations['moderate']!);
      }
      // Don't add "light clothing" or "very light clothing" when it's raining
      // Even if hot, prioritize rain protection
    } else {
      // No rain/snow - use temperature-based recommendations
      if (temperature < 0) {
        recommendations.add(WeatherConstants.clothingRecommendations['cold']!);
      } else if (temperature < 10) {
        recommendations.add(WeatherConstants.clothingRecommendations['cold']!);
      } else if (temperature < 20) {
        recommendations.add(WeatherConstants.clothingRecommendations['moderate']!);
      } else if (temperature < 30) {
        recommendations.add(WeatherConstants.clothingRecommendations['warm']!);
      } else {
        recommendations.add(WeatherConstants.clothingRecommendations['hot']!);
      }
    }
    
    // Additional recommendations
    if (windSpeed > 20) {
      recommendations.add(WeatherConstants.clothingRecommendations['windy']!);
    }
    
    if (uvIndex > 6 && !isRaining && !isSnowing) {
      recommendations.add(WeatherConstants.clothingRecommendations['sunny']!);
    }
    
    // Ensure we always have at least one recommendation
    if (recommendations.isEmpty) {
      recommendations.add('Weather conditions are moderate. Dress comfortably.');
    }
    
    return recommendations;
  }
  
  // Format time
  static String formatTime(DateTime dateTime, {bool includeDate = false}) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    
    if (includeDate) {
      final day = dateTime.day.toString().padLeft(2, '0');
      final month = dateTime.month.toString().padLeft(2, '0');
      return '$day/$month $hour:$minute';
    }
    
    return '$hour:$minute';
  }
  
  // Format date
  static String formatDate(DateTime dateTime) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    return '${days[dateTime.weekday - 1]}, ${months[dateTime.month - 1]} ${dateTime.day}';
  }
  
  // Calculate distance between two coordinates (Haversine formula)
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km
    
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }
  
  static double _toRadians(double degrees) {
    return degrees * (pi / 180);
  }
}

