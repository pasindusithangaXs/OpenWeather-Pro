import 'package:dio/dio.dart';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Connection timeout. Please check your internet connection.';
        case DioExceptionType.badResponse:
          if (error.response?.statusCode == 404) {
            return 'Resource not found.';
          } else if (error.response?.statusCode == 401) {
            return 'Unauthorized. Please check your API key.';
          } else if (error.response?.statusCode == 429) {
            return 'Too many requests. Please try again later.';
          } else if (error.response?.statusCode != null) {
            return 'Server error: ${error.response?.statusCode}';
          }
          return 'An error occurred while fetching data.';
        case DioExceptionType.cancel:
          return 'Request was cancelled.';
        case DioExceptionType.unknown:
          if (error.error.toString().contains('SocketException')) {
            return 'No internet connection. Please check your network.';
          }
          return 'An unknown error occurred.';
        default:
          return 'An error occurred. Please try again.';
      }
    }
    
    if (error is Exception) {
      return error.toString();
    }
    
    return 'An unexpected error occurred.';
  }
}

