import 'package:dio/dio.dart';
import 'package:weathersphere_pro/core/constants/api_constants.dart';
import 'package:weathersphere_pro/core/utils/error_handler.dart';
import 'package:weathersphere_pro/features/weather/data/models/current_weather_model.dart';
import 'package:weathersphere_pro/features/weather/data/models/forecast_model.dart';
import 'package:weathersphere_pro/features/weather/data/models/aqi_model.dart';

abstract class WeatherRemoteDataSource {
  Future<CurrentWeatherModel> getCurrentWeather({
    double? lat,
    double? lon,
    String? cityName,
  });
  
  Future<ForecastModel> getForecast({
    double? lat,
    double? lon,
    String? cityName,
  });
  
  Future<AQIModel> getAirQuality({
    required double lat,
    required double lon,
  });
  
  Future<List<Map<String, dynamic>>> searchCities(String query);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;
  
  WeatherRemoteDataSourceImpl({required this.dio});
  
  @override
  Future<CurrentWeatherModel> getCurrentWeather({
    double? lat,
    double? lon,
    String? cityName,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'appid': ApiConstants.apiKey,
        'units': 'metric',
      };
      
      if (lat != null && lon != null) {
        queryParams['lat'] = lat;
        queryParams['lon'] = lon;
      } else if (cityName != null) {
        queryParams['q'] = cityName;
      } else {
        throw Exception('Either coordinates or city name must be provided');
      }
      
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.currentWeather}',
        queryParameters: queryParams,
      );
      
      try {
        return CurrentWeatherModel.fromJson(response.data);
      } catch (parseError) {
        rethrow;
      }
    } catch (e) {
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }
  
  @override
  Future<ForecastModel> getForecast({
    double? lat,
    double? lon,
    String? cityName,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'appid': ApiConstants.apiKey,
        'units': 'metric',
        'cnt': 40, // 5 days * 8 (3-hour intervals)
      };
      
      if (lat != null && lon != null) {
        queryParams['lat'] = lat;
        queryParams['lon'] = lon;
      } else if (cityName != null) {
        queryParams['q'] = cityName;
      } else {
        throw Exception('Either coordinates or city name must be provided');
      }
      
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.forecast}',
        queryParameters: queryParams,
      );
      
      // Check if response is successful
      if (response.statusCode != 200) {
        throw Exception('Failed to load forecast: ${response.statusCode}');
      }
      
      // Validate response data
      if (response.data == null) {
        throw Exception('Empty forecast data received');
      }
      
      try {
        return ForecastModel.fromJson(response.data);
      } catch (parseError) {
        throw Exception('Failed to parse forecast data: $parseError');
      }
    } catch (e) {
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }
  
  @override
  Future<AQIModel> getAirQuality({
    required double lat,
    required double lon,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.airPollutionUrl,
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': ApiConstants.apiKey,
        },
      );
      
      return AQIModel.fromJson(response.data);
    } catch (e) {
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }
  
  @override
  Future<List<Map<String, dynamic>>> searchCities(String query) async {
    // Validate query first
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty || trimmedQuery.length < 2) {
      return [];
    }
    
    try {
      // Use absolute URL to avoid baseUrl conflicts
      final url = '${ApiConstants.geoUrl}/direct';
      
      // Build query parameters
      final queryParams = <String, dynamic>{
        'q': trimmedQuery,
        'limit': 100, // Maximum limit to get as many results as possible including small cities
        'appid': ApiConstants.apiKey,
      };
      
      // If query doesn't contain country code, try adding Sri Lanka country code for better results
      // This helps get more accurate results for Sri Lankan cities
      if (!trimmedQuery.toLowerCase().contains(', lk') && 
          !trimmedQuery.toLowerCase().contains(', sri lanka') &&
          !trimmedQuery.toLowerCase().contains(' sri lanka')) {
        // First try without country code to get all matches
        // We'll filter results later
      }
      
      final response = await dio.get(
        url,
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      // Check if response is successful
      if (response.statusCode == null || response.statusCode! < 200 || response.statusCode! >= 300) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'Failed to search cities: ${response.statusCode}',
        );
      }
      
      // Validate response data
      if (response.data == null) {
        return [];
      }
      
      // Ensure response.data is a List
      if (response.data is! List) {
        // If it's not a list, it might be an error response
        if (response.data is Map && response.data['message'] != null) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: response.data['message'],
          );
        }
        return [];
      }
      
      final results = List<Map<String, dynamic>>.from(response.data);
      
      // Filter and sort results to prioritize exact matches and relevant cities
      // This helps ensure smaller cities appear in results and filters out irrelevant matches
      final queryLower = trimmedQuery.toLowerCase();
      final queryWords = queryLower.split(' ').where((w) => w.isNotEmpty).toList();
      
      // Filter results to only include cities that actually match the query
      final filteredResults = results.where((city) {
        final cityName = (city['name']?.toString() ?? '').toLowerCase();
        final state = (city['state']?.toString() ?? '').toLowerCase();
        final country = (city['country']?.toString() ?? '').toLowerCase();
        
        // Explicitly exclude "Bandara Bulankumala" unless user is specifically searching for it
        // This city appears to be incorrectly returned by the API for many searches
        final isBandaraBulankumala = cityName.contains('bandara') && cityName.contains('bulankumala');
        if (isBandaraBulankumala) {
          // Only include if user is explicitly searching for "bandara bulankumala" or parts of it
          final searchingForBandara = queryLower == 'bandara bulankumala' || 
                                     queryLower == 'bandara' || 
                                     queryLower == 'bulankumala' ||
                                     queryLower.contains('bandara bulankumala');
          if (!searchingForBandara) {
            return false; // Completely exclude it
          }
        }
        
        // Exact match is always included
        if (cityName == queryLower) return true;
        
        // For queries with 3+ characters, check if city name starts with query
        if (queryLower.length >= 3 && cityName.startsWith(queryLower)) return true;
        
        // For multi-word queries, check if city name contains all query words
        // This helps match "Anuradhapura" when searching for cities in that district
        if (queryWords.length > 1) {
          bool allWordsMatch = true;
          for (final word in queryWords) {
            // Word must be at least 3 characters and must be found in city name or state
            if (word.length >= 3) {
              if (!cityName.contains(word) && !state.contains(word)) {
                allWordsMatch = false;
                break;
              }
            }
          }
          if (allWordsMatch) return true;
        }
        
        // For single-word queries, be very strict
        if (queryWords.length == 1) {
          final word = queryWords[0];
          // Only include if:
          // 1. Query is at least 4 characters AND city name starts with it, OR
          // 2. Query is at least 5 characters AND city name contains it as a whole word
          if (word.length >= 4) {
            if (cityName.startsWith(word) || state.startsWith(word)) {
              return true;
            }
            // For longer queries, allow if it's a whole word in the city name
            if (word.length >= 5) {
              final regex = RegExp(r'\b' + RegExp.escape(word) + r'\b');
              if (regex.hasMatch(cityName) || regex.hasMatch(state)) {
                return true;
              }
            }
          }
        }
        
        return false;
      }).toList();
      
      // Sort results to prioritize exact matches and smaller cities
      filteredResults.sort((a, b) {
        final aName = (a['name']?.toString() ?? '').toLowerCase();
        final bName = (b['name']?.toString() ?? '').toLowerCase();
        final aState = (a['state']?.toString() ?? '').toLowerCase();
        final bState = (b['state']?.toString() ?? '').toLowerCase();
        final aCountry = (a['country']?.toString() ?? '').toLowerCase();
        final bCountry = (b['country']?.toString() ?? '').toLowerCase();
        
        // Explicitly deprioritize "Bandara Bulankumala" unless it's an exact match
        final aIsBandara = aName.contains('bandara') && aName.contains('bulankumala');
        final bIsBandara = bName.contains('bandara') && bName.contains('bulankumala');
        if (aIsBandara && !bIsBandara && queryLower != 'bandara bulankumala') return 1;
        if (!aIsBandara && bIsBandara && queryLower != 'bandara bulankumala') return -1;
        
        // Prioritize exact name matches
        final aExact = aName == queryLower;
        final bExact = bName == queryLower;
        if (aExact && !bExact) return -1;
        if (!aExact && bExact) return 1;
        
        // Then prioritize starts with matches
        final aStartsWith = aName.startsWith(queryLower);
        final bStartsWith = bName.startsWith(queryLower);
        if (aStartsWith && !bStartsWith) return -1;
        if (!aStartsWith && bStartsWith) return 1;
        
        // Prioritize Sri Lankan cities (LK country code)
        final aIsSriLanka = aCountry == 'lk' || aCountry == 'sri lanka';
        final bIsSriLanka = bCountry == 'lk' || bCountry == 'sri lanka';
        if (aIsSriLanka && !bIsSriLanka) return -1;
        if (!aIsSriLanka && bIsSriLanka) return 1;
        
        // Check if state/district matches (important for Sri Lankan cities)
        final aStateMatch = aState.contains(queryLower) || queryLower.contains(aState);
        final bStateMatch = bState.contains(queryLower) || queryLower.contains(bState);
        if (aStateMatch && !bStateMatch) return -1;
        if (!aStateMatch && bStateMatch) return 1;
        
        // Prioritize shorter names (often smaller cities)
        final aLength = aName.length;
        final bLength = bName.length;
        if (aLength != bLength) return aLength.compareTo(bLength);
        
        // If same length, alphabetical
        return aName.compareTo(bName);
      });
      
      return filteredResults;
    } on DioException {
      // Re-throw DioException as-is so error handling can work properly
      // This preserves the error type and details
      rethrow;
    } catch (e) {
      // Wrap other exceptions in DioException
      throw DioException(
        requestOptions: RequestOptions(
          path: '${ApiConstants.geoUrl}/direct',
          method: 'GET',
        ),
        type: DioExceptionType.unknown,
        error: e,
        message: e.toString(),
      );
    }
  }
}

