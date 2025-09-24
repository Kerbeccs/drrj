import 'package:flutter/material.dart';
import '../models/ride_request_model.dart';
import '../services/firebase_service.dart';
import '../services/google_maps_service.dart';

class PassengerViewModel extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final GoogleMapsService _googleMapsService = GoogleMapsService();

  Map<String, dynamic>? _pickupLocation;
  Map<String, dynamic>? _dropoffLocation;
  List<Map<String, dynamic>> _pickupSuggestions = [];
  List<Map<String, dynamic>> _dropoffSuggestions = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _directions;

  Map<String, dynamic>? get pickupLocation => _pickupLocation;
  Map<String, dynamic>? get dropoffLocation => _dropoffLocation;
  List<Map<String, dynamic>> get pickupSuggestions => _pickupSuggestions;
  List<Map<String, dynamic>> get dropoffSuggestions => _dropoffSuggestions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get directions => _directions;

  // Search pickup locations
  Future<void> searchPickupLocations(String query) async {
    if (query.isEmpty) {
      _pickupSuggestions = [];
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      print('🔍 Searching pickup locations for: "$query"'); // Debug log
      final suggestions = await _googleMapsService.searchPlaces(query);
      print('📍 Found ${suggestions.length} pickup suggestions'); // Debug log

      _pickupSuggestions = suggestions;
      _errorMessage = null;
    } catch (e) {
      print('❌ Error searching pickup locations: $e'); // Debug log
      _errorMessage = 'Error searching pickup locations: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search dropoff locations
  Future<void> searchDropoffLocations(String query) async {
    if (query.isEmpty) {
      _dropoffSuggestions = [];
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      print('🔍 Searching dropoff locations for: "$query"'); // Debug log
      final suggestions = await _googleMapsService.searchPlaces(query);
      print('📍 Found ${suggestions.length} dropoff suggestions'); // Debug log

      _dropoffSuggestions = suggestions;
      _errorMessage = null;
    } catch (e) {
      print('❌ Error searching dropoff locations: $e'); // Debug log
      _errorMessage = 'Error searching dropoff locations: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set pickup location
  void setPickupLocation(Map<String, dynamic> location) async {
    try {
      // If we don't have geometry, fetch place details
      if (location['geometry'] == null && location['placeId'] != null) {
        final details =
            await _googleMapsService.getPlaceDetails(location['placeId']);
        if (details != null) {
          _pickupLocation = {
            ...details,
            'placeId': location['placeId'], // Ensure placeId is included
          };
        } else {
          _pickupLocation = location;
        }
      } else {
        // Ensure placeId is included in the location data
        _pickupLocation = {
          ...location,
          if (location['placeId'] != null) 'placeId': location['placeId'],
        };
      }
      _pickupSuggestions = [];
      notifyListeners();
    } catch (e) {
      print('Error setting pickup location: $e');
      _pickupLocation = location;
      _pickupSuggestions = [];
      notifyListeners();
    }
  }

  // Set dropoff location
  void setDropoffLocation(Map<String, dynamic> location) async {
    try {
      // If we don't have geometry, fetch place details
      if (location['geometry'] == null && location['placeId'] != null) {
        final details =
            await _googleMapsService.getPlaceDetails(location['placeId']);
        if (details != null) {
          _dropoffLocation = {
            ...details,
            'placeId': location['placeId'], // Ensure placeId is included
          };
        } else {
          _dropoffLocation = location;
        }
      } else {
        // Ensure placeId is included in the location data
        _dropoffLocation = {
          ...location,
          if (location['placeId'] != null) 'placeId': location['placeId'],
        };
      }
      _dropoffSuggestions = [];
      notifyListeners();
    } catch (e) {
      print('Error setting dropoff location: $e');
      _dropoffLocation = location;
      _dropoffSuggestions = [];
      notifyListeners();
    }
  }

  // Get directions
  Future<void> getDirections() async {
    if (_pickupLocation == null || _dropoffLocation == null) {
      _errorMessage = 'Please select both pickup and dropoff locations';
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      final pickupLat = _pickupLocation!['geometry']['lat'];
      final pickupLng = _pickupLocation!['geometry']['lng'];
      final dropoffLat = _dropoffLocation!['geometry']['lat'];
      final dropoffLng = _dropoffLocation!['geometry']['lng'];

      final directions = await _googleMapsService.getDirections(
          pickupLat, pickupLng, dropoffLat, dropoffLng);

      if (directions != null) {
        _directions = directions;
        _errorMessage = null;
      } else {
        _errorMessage = 'Could not get directions';
      }
    } catch (e) {
      _errorMessage = 'Error getting directions: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create ride request
  Future<bool> createRideRequest(String passengerPhone,
      {String? userId, String? adRidesId}) async {
    if (_pickupLocation == null || _dropoffLocation == null) {
      _errorMessage = 'Please select both pickup and dropoff locations';
      notifyListeners();
      return false;
    }

    try {
      _isLoading = true;
      notifyListeners();

      final rideRequest = RideRequestModel(
        id: '',
        passengerPhone: passengerPhone,
        userId: userId,
        pickup: _pickupLocation!,
        dropoff: _dropoffLocation!,
        status: 'pending',
        createdAt: DateTime.now(),
        adRidesId: adRidesId,
      );

      await _firebaseService.createRideRequest(rideRequest);
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = 'Error creating ride request: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create ride request with userId (convenience method)
  Future<bool> createRideRequestWithUserId({
    required String passengerPhone,
    required String userId,
    String? adRidesId,
  }) async {
    return await createRideRequest(passengerPhone,
        userId: userId, adRidesId: adRidesId);
  }

  // Temporary method to test book ride button (remove this after fixing API)
  void setTestLocations() {
    _pickupLocation = {
      'name': 'Indira Bridge',
      'formattedAddress':
          'Indira Bridge, GIDC Bhat, Hansol, Ahmedabad, Gujarat, India',
      'geometry': {
        'lat': 23.0913017,
        'lng': 72.6299511,
      },
      'placeId':
          'EjtJbmRpcmEgQnJpZGdlLCBHSURDIEJoYXQsIEhhbnNvbCwgQWhtZWRhYmFkLCBHdWphcmF0LCBJbmRpYSIuKiwKFAoSCR0D9WFCgV45EZy2sSnzjk6rEhQKEgn973LlfIFeORGXYHPLhnQhMg',
    };

    _dropoffLocation = {
      'name': 'River Front Park',
      'formattedAddress':
          'River Front Park, Sabarmati Riverfront Walkway West, Narayan Nagar Society, Kocharab, Paldi, Ahmedabad, Gujarat, India',
      'geometry': {
        'lat': 23.0147543,
        'lng': 72.5730325,
      },
      'placeId': 'ChIJleh1h6uFXjkRV9nL62tHgQ8',
    };

    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset form
  void resetForm() {
    _pickupLocation = null;
    _dropoffLocation = null;
    _pickupSuggestions = [];
    _dropoffSuggestions = [];
    _directions = null;
    _errorMessage = null;
    notifyListeners();
  }
}
