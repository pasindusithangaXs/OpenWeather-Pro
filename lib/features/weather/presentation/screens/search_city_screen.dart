import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:weathersphere_pro/features/weather/presentation/providers/weather_provider.dart';
import 'package:weathersphere_pro/core/widgets/loading_widget.dart';
import 'package:weathersphere_pro/core/widgets/empty_state_widget.dart';
import 'package:weathersphere_pro/core/utils/error_handler.dart';

class SearchCityScreen extends ConsumerStatefulWidget {
  const SearchCityScreen({super.key});
  
  @override
  ConsumerState<SearchCityScreen> createState() => _SearchCityScreenState();
}

class _SearchCityScreenState extends ConsumerState<SearchCityScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounceTimer;
  
  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }
  
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }
  
  void _onSearchChanged() {
    // Debounce search to avoid too many API calls
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _searchQuery = _searchController.text.trim();
        });
      }
    });
  }
  
  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }
  
  @override
  Widget build(BuildContext context) {
    // Only watch provider if query is valid
    final shouldSearch = _searchQuery.isNotEmpty && _searchQuery.trim().length >= 2;
    final searchAsync = shouldSearch 
        ? ref.watch(citySearchProvider(_searchQuery))
        : null;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search City'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black87
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
              decoration: InputDecoration(
                hintText: 'Enter city name (e.g., Anuradhapura, Kandy)',
                hintStyle: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[600]
                      : Theme.of(context).textTheme.bodyMedium?.color,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[700]
                      : Theme.of(context).iconTheme.color,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[700]
                              : Theme.of(context).iconTheme.color,
                        ),
                        onPressed: _clearSearch,
                        tooltip: 'Clear',
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                // Trigger search immediately on submit
                _debounceTimer?.cancel();
                setState(() {
                  _searchQuery = value.trim();
                });
              },
            ),
          ),
          Expanded(
            child: _searchQuery.isEmpty || _searchQuery.trim().length < 2
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Enter at least 2 characters to search',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Search for cities worldwide',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : searchAsync == null
                    ? const Center(child: CircularProgressIndicator())
                    : searchAsync.when(
                        data: (cities) {
                          if (cities.isEmpty) {
                            return EmptyStateWidget(
                              message: 'No cities found for "$_searchQuery".\nTry a different search term.',
                              assetPath: 'assets/lottie/empty.json',
                            );
                          }
                          
                          return RefreshIndicator(
                            onRefresh: () async {
                              ref.invalidate(citySearchProvider(_searchQuery));
                            },
                            child: ListView.builder(
                              itemCount: cities.length,
                              itemBuilder: (context, index) {
                                final city = cities[index];
                                final cityName = city['name']?.toString() ?? 'Unknown';
                                final state = city['state']?.toString();
                                final country = city['country']?.toString() ?? '';
                                
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    leading: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.location_city,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    title: Text(
                                      cityName,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      state != null && state.isNotEmpty
                                          ? '$state, $country'
                                          : country,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    trailing: Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: Colors.grey.shade400,
                                    ),
                                    onTap: () {
                                      // Ensure lat and lon are doubles
                                      final lat = (city['lat'] is num) 
                                          ? (city['lat'] as num).toDouble() 
                                          : double.tryParse(city['lat']?.toString() ?? '0') ?? 0.0;
                                      final lon = (city['lon'] is num) 
                                          ? (city['lon'] as num).toDouble() 
                                          : double.tryParse(city['lon']?.toString() ?? '0') ?? 0.0;
                                      
                                      if (lat != 0.0 && lon != 0.0) {
                                        Navigator.pop(context, {
                                          'name': cityName,
                                          'lat': lat,
                                          'lon': lon,
                                          'country': country,
                                        });
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Invalid city coordinates'),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const LoadingWidget(message: 'Searching cities...'),
                        error: (error, stackTrace) {
                          final errorMessage = _getErrorMessage(error);
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.error_outline,
                                      size: 48,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    'Error searching cities',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: Text(
                                      errorMessage,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey.shade700,
                                        height: 1.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      // Invalidate and refresh
                                      ref.invalidate(citySearchProvider(_searchQuery));
                                    },
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Retry'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
  
  String _getErrorMessage(dynamic error) {
    // Handle DioException specifically
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Request timed out.\nPlease check your internet connection and try again.';
        case DioExceptionType.connectionError:
          // Check the underlying error
          final errorString = (error.error?.toString() ?? error.message ?? '').toLowerCase();
          if (errorString.contains('failed host lookup') ||
              errorString.contains('socketexception') ||
              errorString.contains('network is unreachable') ||
              errorString.contains('connection refused')) {
            return 'No internet connection.\nPlease check your network and try again.';
          }
          return 'Cannot connect to server.\nPlease check your internet connection.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 401) {
            return 'Invalid API key.\nPlease check your configuration.';
          } else if (statusCode == 429) {
            return 'Too many requests.\nPlease try again in a moment.';
          } else if (statusCode == 404) {
            return 'Service not found.\nPlease try again later.';
          } else {
            return 'Server error (${statusCode ?? 'unknown'}).\nPlease try again later.';
          }
        case DioExceptionType.cancel:
          return 'Request was cancelled.\nPlease try again.';
        case DioExceptionType.unknown:
          final errorString = (error.error?.toString() ?? error.message ?? '').toLowerCase();
          if (errorString.contains('socketexception') ||
              errorString.contains('failed host lookup') ||
              errorString.contains('network') ||
              errorString.contains('connection')) {
            return 'No internet connection.\nPlease check your network and try again.';
          }
          return 'An unexpected error occurred.\nPlease try again.';
        default:
          return 'An error occurred while searching.\nPlease try again.';
      }
    }
    
    // Handle Exception types
    if (error is Exception) {
      final errorString = error.toString().toLowerCase();
      if (errorString.contains('connection') ||
          errorString.contains('network') ||
          errorString.contains('socket') ||
          errorString.contains('failed host lookup')) {
        return 'No internet connection.\nPlease check your network and try again.';
      }
    }
    
    // Fallback to ErrorHandler for other errors
    return ErrorHandler.getErrorMessage(error);
  }
}

