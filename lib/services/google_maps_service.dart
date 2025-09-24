import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';

class GoogleMapsService {
  static const String _apiKey = 'AIzaSyAircz9nmoV97W_sRVb5HCa6kStU_PflI0';

  // Cache for search results to avoid repeated API calls
  static final Map<String, List<Map<String, dynamic>>> _searchCache = {};
  static final Map<String, Map<String, dynamic>> _placeDetailsCache = {};

  // Get current location using GPS
  Future<Map<String, double>?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception(
            'Location services are disabled. Please enable GPS in your device settings.');
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception(
              'Location permission denied. This app needs location access to work properly. Please go to Settings > Apps > DRRJ Ride App > Permissions and enable Location.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Location permissions are permanently denied. Please go to Settings > Apps > DRRJ Ride App > Permissions and enable Location to use this app.');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10), // Add timeout
      );

      return {
        'lat': position.latitude,
        'lng': position.longitude,
      };
    } catch (e) {
      print('Error getting current location: $e');

      // Return a default location as fallback
      return {
        'lat': 40.7128, // New York coordinates as fallback
        'lng': -74.0060,
      };
    }
  }

  // Search places using Google Places API - OPTIMIZED VERSION
  Future<List<Map<String, dynamic>>> searchPlaces(String query,
      {double? lat, double? lng}) async {
    try {
      // Check cache first
      final cacheKey = '${query.toLowerCase()}_${lat ?? 0}_${lng ?? 0}';
      if (_searchCache.containsKey(cacheKey)) {
        print('📍 Using cached results for: "$query"');
        return _searchCache[cacheKey]!;
      }

      // Use the optimized Places API endpoint with more fields
      String url =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${Uri.encodeComponent(query)}&key=$_apiKey&types=establishment|geocode&language=en';

      if (lat != null && lng != null) {
        url += '&location=$lat,$lng&radius=50000'; // 50km radius
      }

      print('🔍 Searching for: "$query"');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final predictions = data['predictions'] as List;

          // Limit results to top 5 for faster performance
          final limitedPredictions = predictions.take(5).toList();

          List<Map<String, dynamic>> results = [];

          // Process predictions in parallel for better performance
          final futures = limitedPredictions.map((prediction) async {
            final placeId = prediction['place_id'];

            // Check place details cache
            if (_placeDetailsCache.containsKey(placeId)) {
              return _placeDetailsCache[placeId]!;
            }

            // Get place details
            final details = await getPlaceDetails(placeId);
            if (details != null) {
              // Cache the place details
              _placeDetailsCache[placeId] = details;
              return details;
            }
            return null;
          });

          // Wait for all place details to load
          final placeDetails = await Future.wait(futures);

          // Filter out null results and create final results
          for (int i = 0; i < limitedPredictions.length; i++) {
            final prediction = limitedPredictions[i];
            final details = placeDetails[i];

            if (details != null) {
              results.add({
                'placeId': prediction['place_id'],
                'name': prediction['structured_formatting']?['main_text'] ??
                    prediction['description'],
                'formattedAddress': prediction['description'],
                'geometry': details['geometry'],
              });
            }
          }

          // Cache the results
          _searchCache[cacheKey] = results;

          print('📍 Found ${results.length} optimized results for: "$query"');
          return results;
        } else {
          print(
              'API Error: ${data['status']} - ${data['error_message'] ?? 'Unknown error'}');
        }
      }
      return [];
    } catch (e) {
      print('Error searching places: $e');
      return [];
    }
  }

  // Get place details with coordinates - OPTIMIZED
  Future<Map<String, dynamic>?> getPlaceDetails(String placeId) async {
    try {
      // Check cache first
      if (_placeDetailsCache.containsKey(placeId)) {
        return _placeDetailsCache[placeId]!;
      }

      final url =
          'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=name,formatted_address,geometry&key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final place = data['result'];
          final result = {
            'placeId': placeId,
            'name': place['name'],
            'formattedAddress': place['formatted_address'],
            'geometry': {
              'lat': place['geometry']['location']['lat'],
              'lng': place['geometry']['location']['lng'],
            },
          };

          // Cache the result
          _placeDetailsCache[placeId] = result;
          return result;
        }
      }
      return null;
    } catch (e) {
      print('Error getting place details: $e');
      return null;
    }
  }

  // Clear cache to free memory
  void clearCache() {
    _searchCache.clear();
    _placeDetailsCache.clear();
    print('🗑️ Location search cache cleared');
  }

  // Get directions between two points
  Future<Map<String, dynamic>?> getDirections(double originLat,
      double originLng, double destLat, double destLng) async {
    try {
      final url =
          'https://maps.googleapis.com/maps/api/directions/json?origin=$originLat,$originLng&destination=$destLat,$destLng&key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final route = data['routes'][0]['legs'][0];
          return {
            'distance': route['distance']['text'],
            'duration': route['duration']['text'],
            'startAddress': route['start_address'],
            'endAddress': route['end_address'],
            'polyline': route['polyline']['points'],
          };
        }
      }
      return null;
    } catch (e) {
      print('Error getting directions: $e');
      return null;
    }
  }

  // Calculate distance between two points (simplified version)
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    // Simple distance calculation (you can implement Haversine formula later)
    final dx = lat2 - lat1;
    final dy = lng2 - lng1;
    return (dx * dx + dy * dy) * 111000; // Rough conversion to meters
  }
}
