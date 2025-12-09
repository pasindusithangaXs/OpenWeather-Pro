import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:weathersphere_pro/core/constants/api_constants.dart';
import 'package:weathersphere_pro/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:weathersphere_pro/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weathersphere_pro/features/weather/domain/repositories/weather_repository.dart';
import 'package:weathersphere_pro/features/favorites/favorite_model.dart';

class InjectionContainer {
  static Future<void> init() async {
    try {
      // Initialize Hive with timeout
      await Hive.initFlutter().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          // Continue even if Hive init times out
          // The app can work without local storage
        },
      );
      
      // Register Hive adapters
      if (!Hive.isAdapterRegistered(0)) {
        try {
          Hive.registerAdapter(FavoriteModelAdapter());
        } catch (e) {
          // Adapter might already be registered or not generated yet
          // Silently handle - adapter registration errors are non-critical
        }
      }
    } catch (e) {
      // Continue even if Hive initialization fails
      // The app can work without local storage (favorites won't persist)
    }
  }
  
  // Dio instance
  static Dio get dio {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
    
    // Only add logger in debug mode
    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ));
    }
    
    return dio;
  }
  
  // Data Sources
  static WeatherRemoteDataSource get weatherRemoteDataSource {
    return WeatherRemoteDataSourceImpl(dio: dio);
  }
  
  // Repositories
  static WeatherRepository get weatherRepository {
    return WeatherRepositoryImpl(
      remoteDataSource: weatherRemoteDataSource,
    );
  }
}

