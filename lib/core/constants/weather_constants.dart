class WeatherConstants {
  // Weather Condition Codes (OpenWeatherMap)
  static const Map<String, String> weatherIcons = {
    '01d': 'sunny', // clear sky day
    '01n': 'night', // clear sky night
    '02d': 'cloudy', // few clouds day
    '02n': 'cloudy', // few clouds night
    '03d': 'cloudy', // scattered clouds
    '03n': 'cloudy',
    '04d': 'cloudy', // broken clouds
    '04n': 'cloudy',
    '09d': 'rainy', // shower rain
    '09n': 'rainy',
    '10d': 'rainy', // rain
    '10n': 'rainy',
    '11d': 'thunder', // thunderstorm
    '11n': 'thunder',
    '13d': 'snow', // snow
    '13n': 'snow',
    '50d': 'cloudy', // mist
    '50n': 'cloudy',
  };
  
  // Weather Background Gradients
  static const Map<String, List<int>> weatherGradients = {
    'sunny': [0xFF4A90E2, 0xFF87CEEB], // Blue to Sky Blue
    'cloudy': [0xFF6C7A89, 0xFF95A5A6], // Gray to Light Gray
    'rainy': [0xFF34495E, 0xFF5D6D7E], // Dark Gray to Gray
    'thunder': [0xFF2C3E50, 0xFF34495E], // Dark Blue to Dark Gray
    'snow': [0xFFE8F4F8, 0xFFBDC3C7], // Light Blue to Gray
    'night': [0xFF1A1A2E, 0xFF16213E], // Dark Blue to Darker Blue
  };
  
  // Wind Direction Names
  static const List<String> windDirections = [
    'N', 'NNE', 'NE', 'ENE',
    'E', 'ESE', 'SE', 'SSE',
    'S', 'SSW', 'SW', 'WSW',
    'W', 'WNW', 'NW', 'NNW',
  ];
  
  // Clothing Recommendations
  static const Map<String, String> clothingRecommendations = {
    'cold': 'Wear a warm jacket, gloves, and a hat',
    'moderate': 'Wear a light jacket or sweater',
    'warm': 'Wear light clothing',
    'hot': 'Wear very light clothing and stay hydrated',
    'rainy': 'Carry an umbrella and wear waterproof clothing',
    'windy': 'Avoid loose clothing and secure your belongings',
    'sunny': 'Wear sunscreen and a hat',
    'snowy': 'Wear warm boots and waterproof outerwear',
  };
  
  // UV Index Levels
  static const Map<int, String> uvIndexLevels = {
    0: 'Low',
    3: 'Moderate',
    6: 'High',
    8: 'Very High',
    11: 'Extreme',
  };
  
  // AQI Categories
  static const Map<int, String> aqiCategories = {
    1: 'Good',
    2: 'Fair',
    3: 'Moderate',
    4: 'Poor',
    5: 'Very Poor',
  };
}

