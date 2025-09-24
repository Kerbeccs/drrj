import 'package:flutter/material.dart';
import '../models/ride_request_model.dart';
import '../services/firebase_service.dart';
import '../services/google_maps_service.dart';

class DriverViewModel extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final GoogleMapsService _googleMapsService = GoogleMapsService();

  String _carNumber = '';
  int _seatCount = 0;
  Map<String, double>? _currentLocation;
  List<RideRequestModel> _pendingRides = [];
  List<Map<String, dynamic>> _locationSuggestions = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLocationTracking = false;

  String get carNumber => _carNumber;
  int get seatCount => _seatCount;
  Map<String, double>? get currentLocation => _currentLocation;
  List<RideRequestModel> get pendingRides => _pendingRides;
  List<Map<String, dynamic>> get locationSuggestions => _locationSuggestions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLocationTracking => _isLocationTracking;

  // Initialize driver data from logged-in user
  void initializeFromUser(String? carNumber) {
    if (carNumber != null && carNumber.isNotEmpty) {
      _carNumber = carNumber;
      notifyListeners();
    }
  }

  // Set car number
  void setCarNumber(String carNumber) {
    _carNumber = carNumber;
    notifyListeners();
  }

  // Set seat count
  void setSeatCount(int seatCount) {
    _seatCount = seatCount;
    notifyListeners();
  }

  // Search for locations
  Future<void> searchLocation(String query) async {
    if (query.isEmpty) {
      _locationSuggestions = [];
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      print('🔍 Driver searching locations for: "$query"'); // Debug log
      final suggestions = await _googleMapsService.searchPlaces(query);
      print(
          '📍 Driver found ${suggestions.length} location suggestions'); // Debug log

      _locationSuggestions = suggestions;
      _errorMessage = null;
    } catch (e) {
      print('❌ Driver error searching locations: $e'); // Debug log
      _errorMessage = 'Error searching locations: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set location from search result
  void setLocationFromSearch(Map<String, dynamic> location) {
    if (location['geometry'] != null &&
        location['geometry']['lat'] != null &&
        location['geometry']['lng'] != null) {
      _currentLocation = {
        'lat': location['geometry']['lat'].toDouble(),
        'lng': location['geometry']['lng'].toDouble(),
      };
      _locationSuggestions = [];
      _errorMessage = null;
      notifyListeners();

      // Save location as draft
      _saveLocationDraft();
    }
  }

  // Get current location
  Future<void> getCurrentLocation() async {
    try {
      _isLoading = true;
      notifyListeners();

      final position = await _googleMapsService.getCurrentLocation();
      if (position != null) {
        _currentLocation = {
          'lat': position['lat'] ?? 0.0,
          'lng': position['lng'] ?? 0.0,
        };
        _errorMessage = null;

        // Save location as draft
        _saveLocationDraft();
      } else {
        _errorMessage = 'Could not get current location. Please try again.';
      }
    } catch (e) {
      _errorMessage = 'Error getting location: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Start location tracking
  Future<void> startLocationTracking(String driverId) async {
    if (_currentLocation == null) {
      await getCurrentLocation();
    }

    if (_currentLocation != null) {
      _isLocationTracking = true;
      notifyListeners();

      // Save initial location
      await _firebaseService.saveDriverLocation(
        driverId,
        _currentLocation!['lat']!,
        _currentLocation!['lng']!,
      );

      // Start periodic location updates (every 30 seconds)
      // In a real app, you might want to use a timer or background service
      _updateLocationPeriodically(driverId);
    }
  }

  // Stop location tracking
  void stopLocationTracking() {
    _isLocationTracking = false;
    notifyListeners();
  }

  // Update location periodically
  void _updateLocationPeriodically(String driverId) {
    // This is a simplified version. In a real app, you'd use a proper timer
    if (_isLocationTracking) {
      Future.delayed(const Duration(seconds: 30), () async {
        if (_isLocationTracking) {
          await getCurrentLocation();
          if (_currentLocation != null) {
            await _firebaseService.saveDriverLocation(
              driverId,
              _currentLocation!['lat']!,
              _currentLocation!['lng']!,
            );
          }
          _updateLocationPeriodically(driverId);
        }
      });
    }
  }

  // Save driver details
  Future<bool> saveDriverDetails(String driverId, {String? adRidesId}) async {
    if (_carNumber.isEmpty || _seatCount <= 0) {
      _errorMessage = 'Please enter valid car number and seat count';
      notifyListeners();
      return false;
    }

    if (_currentLocation == null) {
      _errorMessage = 'Please set your current location';
      notifyListeners();
      return false;
    }

    try {
      _isLoading = true;
      notifyListeners();

      await _firebaseService.saveDriverDetails(
        driverId,
        _carNumber,
        _seatCount,
        lat: _currentLocation!['lat']!,
        lng: _currentLocation!['lng']!,
        adRidesId: adRidesId,
      );
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = 'Error saving driver details: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load pending ride requests - TEMPORARILY DISABLED due to Firestore index issue
  Future<void> loadPendingRides() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Temporarily disable loading rides to avoid Firestore index error
      // TODO: Create Firestore composite index for ride requests
      // TODO: Re-enable this functionality after index is created

      _pendingRides = []; // Empty list for now
      _errorMessage = null;

      print(
          '⚠️ Pending rides loading temporarily disabled - Firestore index needed');
    } catch (e) {
      _errorMessage = 'Error loading pending rides: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Accept ride request
  Future<bool> acceptRide(
      String rideId, String driverId, String driverPhone) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firebaseService.updateRideRequestStatus(
        rideId,
        'accepted',
        driverId: driverId,
        driverPhone: driverPhone,
      );

      // Reload pending rides
      await loadPendingRides();
      return true;
    } catch (e) {
      _errorMessage = 'Error accepting ride: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save location as draft
  void _saveLocationDraft() {
    // Save to local storage or shared preferences
    // For now, we'll just print it (you can implement proper storage later)
    if (_currentLocation != null) {
      print(
          '📍 Location draft saved: ${_currentLocation!['lat']}, ${_currentLocation!['lng']}');
    }
  }

  // Load location draft
  void loadLocationDraft() {
    // Load from local storage or shared preferences
    // For now, we'll just check if there's a saved location
    // You can implement proper storage later
    print('📍 Loading location draft...');
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset form
  void resetForm() {
    _carNumber = '';
    _seatCount = 0;
    _currentLocation = null;
    _pendingRides = [];
    _locationSuggestions = [];
    _errorMessage = null;
    _isLocationTracking = false;
    notifyListeners();
  }
}
