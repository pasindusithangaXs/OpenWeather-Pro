# WeatherSphere Pro

A comprehensive, production-grade weather mobile application built with Flutter using Clean Architecture, Riverpod state management, and modern Material 3 UI.

## 🌟 Features

### Core Features
- ✅ Location-based weather
- ✅ Search cities
- ✅ 5-day forecast
- ✅ Favorites with CRUD (Hive)
- ✅ Weather alerts
- ✅ Region filtering

### Advanced Features
- ✅ Wind Direction Compass (animated)
- ✅ Pull-to-Refresh Weather
- ✅ Dynamic Weather Icons (Lottie animations)
- ✅ Background Changes Based on Weather
- ✅ Weather-Based Notifications
- ✅ Air Quality Index (AQI) with health recommendations
- ✅ Sunrise & Sunset Visualization
- ✅ Hourly Weather Timeline
- ✅ Weather News Cards
- ✅ Weather Radar Map (OpenWeatherMap Layers API)
- ✅ Clothing Recommendation System
- ✅ Travel Mode (multi-city dashboard)
- ✅ Weather History with Syncfusion Charts
- ✅ Chat-like Weather Assistant
- ✅ Animations Everywhere (Hero, Fade, Slide, etc.)
- ✅ Humidity With Animated Water Drop
- ✅ UV Index With Color Bar
- ✅ Feels Like vs Actual Temp Comparison
- ✅ Weather Sound Effects (optional)
- ✅ Share Weather Card as Image
- ✅ Cloud Coverage Gauge Meter

## 📱 Screens

1. **Splash Screen** - Animated Lottie splash
2. **Onboarding Screens** - 3-page onboarding flow
3. **Home Screen** - Main weather dashboard
4. **Search City Screen** - City search with autocomplete
5. **City Weather Details Screen** - Detailed weather view
6. **Hourly Forecast Screen** - Hourly weather timeline
7. **5-Day Forecast Screen** - Extended forecast
8. **Favorites Screen** - Manage favorite cities (CRUD)
9. **Alerts Screen** - Weather alerts and notifications
10. **AQI Screen** - Air Quality Index with pollutants
11. **Weather History Screen** - Historical data with charts
12. **Radar Map Screen** - Interactive weather map
13. **Travel Planner Screen** - Multi-city travel dashboard
14. **Clothing Recommendation Screen** - Weather-based clothing advice
15. **Weather Assistant Chatbot Screen** - AI-like weather assistant
16. **Settings Screen** - Theme, units, sounds configuration
17. **About Screen** - App information

## 🏗️ Architecture

The app follows **Clean Architecture** principles with feature-based structure:

```
lib/
  core/
    theme/          # App themes (Light/Dark)
    constants/      # API, App, Weather constants
    utils/          # Utility functions
    widgets/        # Reusable widgets
    di/             # Dependency injection
  services/
    notification/  # Local notifications
    location/       # Location services
  features/
    weather/
      data/         # Models, DataSources, Repositories
      domain/       # Entities, Repository interfaces, UseCases
      presentation/ # Providers, Screens, Widgets
    favorites/     # Favorites feature
    alerts/         # Weather alerts
    aqi/            # Air Quality Index
    history/        # Weather history
    travel/         # Travel planner
    assistant/      # Weather assistant
    settings/       # App settings
```

## 🛠️ Tech Stack

- **Flutter** (latest)
- **Riverpod** - State management
- **Dio** - HTTP client
- **Hive** - Local storage & caching
- **Lottie** - Animations
- **Syncfusion Charts** - Data visualization
- **Google Maps** - Maps integration
- **OpenWeatherMap API** - Weather data
- **flutter_local_notifications** - Local notifications
- **share_plus** - Share functionality
- **audioplayers** - Sound effects (optional)

## 📦 Setup Instructions

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- OpenWeatherMap API key

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd weather-app-pro
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API Key**
   
   Open `lib/core/constants/api_constants.dart` and replace `YOUR_API_KEY_HERE` with your OpenWeatherMap API key:
   ```dart
   static const String apiKey = 'YOUR_ACTUAL_API_KEY';
   ```
   
   Get your API key from: https://openweathermap.org/api

4. **Generate code (for models with json_serializable)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Initialize Hive adapters**
   
   Run the build_runner to generate Hive adapters:
   ```bash
   flutter pub run build_runner build
   ```

6. **Add Lottie animations**
   
   Place Lottie JSON files in `assets/lottie/`:
   - `splash.json`
   - `loading.json`
   - `error.json`
   - `empty.json`
   - `weather.json`
   - `sunny.json`
   - `cloudy.json`
   - `rainy.json`
   - `thunder.json`
   - `snow.json`
   - `night.json`
   - `aqi.json`
   - `travel.json`
   
   You can download free Lottie animations from:
   - https://lottiefiles.com/

7. **Android Configuration**
   
   Add to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
   ```
   
   For Google Maps, add your API key in `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
   ```

8. **iOS Configuration**
   
   Add to `ios/Runner/Info.plist`:
   ```xml
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>We need your location to show weather information</string>
   <key>NSLocationAlwaysUsageDescription</key>
   <string>We need your location to show weather information</string>
   ```

## 🚀 Running the App

```bash
# Run on connected device/emulator
flutter run

# Build APK
flutter build apk --release

# Build iOS (requires macOS and Xcode)
flutter build ios --release
```

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/unit/weather_repository_test.dart
```

### Test Coverage
- 5 unit tests
- 3 widget tests
- 1 integration test

## 📝 Code Generation

The project uses code generation for:
- JSON serialization (`json_serializable`)
- Hive adapters (`hive_generator`)
- Riverpod providers (`riverpod_generator`)

Run code generation:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Watch for changes:
```bash
flutter pub run build_runner watch
```

## 🎨 UI/UX Design

- **Material 3** design system
- **Dynamic gradients** based on weather conditions
- **Smooth animations** using Lottie and Flutter animations
- **Responsive layout** for different screen sizes
- **Dark mode** support
- **Accessibility** features

## 📚 API Documentation

The app uses OpenWeatherMap API:
- Current Weather API
- 5 Day / 3 Hour Forecast API
- Air Pollution API
- Geocoding API
- One Call API (for historical data)

API Documentation: https://openweathermap.org/api

## 🔧 Configuration

### Units Configuration
- Temperature: Celsius / Fahrenheit
- Wind Speed: km/h / mph
- Pressure: hPa / inHg

### Theme Configuration
- Light mode
- Dark mode
- System default

## 🐛 Known Issues & Fixes

1. **Lottie files missing**: Add Lottie JSON files to `assets/lottie/` directory
2. **API key not set**: Configure your OpenWeatherMap API key in `api_constants.dart`
3. **Location permissions**: Ensure location permissions are granted
4. **Build errors**: Run `flutter pub get` and `flutter pub run build_runner build`

## 📄 License

This project is licensed under the MIT License.

## 👥 Contributors

- Development Team

## 📞 Support

For issues and questions, please open an issue on GitHub.

## 🔗 References

1. Flutter Documentation. (2024). *Flutter - Beautiful native apps in record time*. https://flutter.dev/docs
2. OpenWeatherMap. (2024). *Weather API Documentation*. https://openweathermap.org/api
3. Riverpod. (2024). *Riverpod - A simple way to access state from anywhere*. https://riverpod.dev
4. Hive. (2024). *Hive - Lightweight and blazing fast key-value database*. https://docs.hivedb.dev
5. LottieFiles. (2024). *Lottie - The world's largest library of free-to-use animations*. https://lottiefiles.com

---

**Note**: This is a comprehensive weather app implementation. Make sure to:
1. Add your OpenWeatherMap API key
2. Add Lottie animation files
3. Configure Google Maps API key (for map features)
4. Run code generation commands
5. Test on physical devices for location services

Happy coding! 🌤️
