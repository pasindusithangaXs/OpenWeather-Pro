import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/core/di/injection_container.dart';
import 'package:weathersphere_pro/core/theme/app_theme.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/splash_screen.dart';
import 'package:weathersphere_pro/services/notification/notification_service.dart';
import 'package:weathersphere_pro/features/favorites/favorites_screen.dart';
import 'package:weathersphere_pro/features/settings/settings_screen.dart';
import 'package:weathersphere_pro/features/aqi/aqi_screen.dart';
import 'package:weathersphere_pro/features/travel/travel_screen.dart';
import 'package:weathersphere_pro/features/history/history_screen.dart';
import 'package:weathersphere_pro/features/alerts/alerts_screen.dart';
import 'package:weathersphere_pro/features/assistant/assistant_screen.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/about_screen.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/hourly_forecast_screen.dart';
import 'package:weathersphere_pro/features/clothing/clothing_recommendation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  await InjectionContainer.init();
  
  // Initialize notifications
  await NotificationService.initialize();
  
  runApp(
    const ProviderScope(
      child: WeatherSphereApp(),
    ),
  );
}

class WeatherSphereApp extends StatelessWidget {
  const WeatherSphereApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeatherSphere Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      routes: {
        '/favorites': (context) => const FavoritesScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/travel': (context) => const TravelScreen(),
        '/history': (context) => const HistoryScreen(),
        '/alerts': (context) => const AlertsScreen(),
        '/assistant': (context) => const AssistantScreen(),
        '/about': (context) => const AboutScreen(),
      },
      onGenerateRoute: (settings) {
        PageRouteBuilder pageRouteBuilder(Widget page) {
          return PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => page,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.ease;

              var tween = Tween(begin: begin, end: end).chain(
                CurveTween(curve: curve),
              );

              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          );
        }

        if (settings.name == '/aqi') {
          final args = settings.arguments as Map<String, dynamic>;
          return pageRouteBuilder(
            AQIScreen(
              lat: args['lat'] as double,
              lon: args['lon'] as double,
            ),
          );
        }
        if (settings.name == '/hourly_forecast') {
          final args = settings.arguments as Map<String, dynamic>;
          return pageRouteBuilder(
            HourlyForecastScreen(
              lat: args['lat'] as double,
              lon: args['lon'] as double,
              cityName: args['cityName'] as String,
            ),
          );
        }
        if (settings.name == '/clothing') {
          final args = settings.arguments as Map<String, dynamic>;
          return pageRouteBuilder(
            ClothingRecommendationScreen(
              lat: args['lat'] as double,
              lon: args['lon'] as double,
              cityName: args['cityName'] as String,
            ),
          );
        }
        return null;
      },
    );
  }
}
