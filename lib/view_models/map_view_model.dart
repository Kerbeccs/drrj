import 'package:flutter/material.dart';
import '../models/rides_model.dart';
import '../models/ride_request_model.dart';
import '../services/firebase_service.dart';

class MapViewModel extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  RidesModel? _currentRide;
  List<RideRequestModel> _rideRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  RidesModel? get currentRide => _currentRide;
  List<RideRequestModel> get rideRequests => _rideRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load ride details including all ride requests
  Future<void> loadRideDetails(RidesModel ridesData) async {
    _isLoading = true;
    _errorMessage = null;
    _currentRide = ridesData;
    notifyListeners();

    try {
      // Fetch all ride requests for this ride
      _rideRequests =
          await _firebaseService.getRideRequestsByIds(ridesData.rideIds);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Error loading ride details: ${e.toString()}';
      print('Error loading ride details: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load driver's assigned rides
  Future<void> loadDriverRides(String driverId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ridesData = await _firebaseService.getRidesByDriverId(driverId);
      if (ridesData != null) {
        _currentRide = ridesData;
        _rideRequests =
            await _firebaseService.getRideRequestsByIds(ridesData.rideIds);
        _errorMessage = null;
      } else {
        _currentRide = null;
        _rideRequests = [];
        _errorMessage = 'No rides assigned to this driver';
      }
    } catch (e) {
      _errorMessage = 'Error loading driver rides: ${e.toString()}';
      print('Error loading driver rides: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load passenger's ride
  Future<void> loadPassengerRide(String rideRequestId) async {
    print('🔄 MapViewModel: Loading passenger ride for ID: $rideRequestId');
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔍 Searching rides collection for ride request: $rideRequestId');
      final ridesData =
          await _firebaseService.getRidesByRideRequestId(rideRequestId);

      if (ridesData != null) {
        print(
            '✅ Found rides data: ${ridesData.id} with ${ridesData.rideIds.length} ride IDs');
        print(
            '📍 Start location: ${ridesData.startLatitude}, ${ridesData.startLongitude}');
        print('🚗 Driver: ${ridesData.allocatedDriver}');

        _currentRide = ridesData;
        _rideRequests =
            await _firebaseService.getRideRequestsByIds(ridesData.rideIds);

        print('📋 Loaded ${_rideRequests.length} ride requests for route');
        _errorMessage = null;
      } else {
        print('❌ No rides data found for ride request: $rideRequestId');
        _currentRide = null;
        _rideRequests = [];
        _errorMessage = 'Your ride has not been assigned to a driver yet';
      }
    } catch (e) {
      _errorMessage = 'Error loading passenger ride: ${e.toString()}';
      print('❌ Error loading passenger ride: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
      print(
          '🔄 MapViewModel: Loading complete. Current ride: ${_currentRide?.id}');
    }
  }

  // Get route waypoints for Google Maps
  List<Map<String, double>> getRouteWaypoints() {
    if (_currentRide == null || _rideRequests.isEmpty) return [];

    final waypoints = <Map<String, double>>[];

    // Add start location
    if (_currentRide!.hasValidStartLocation) {
      waypoints.add({
        'lat': _currentRide!.startLatitude,
        'lng': _currentRide!.startLongitude,
      });
    }

    // Add all dropoff locations as waypoints
    for (final ride in _rideRequests) {
      if (ride.dropoff['geometry'] != null) {
        waypoints.add({
          'lat': ride.dropoff['geometry']['lat'].toDouble(),
          'lng': ride.dropoff['geometry']['lng'].toDouble(),
        });
      }
    }

    return waypoints;
  }

  // Get pickup locations for reference
  List<Map<String, double>> getPickupLocations() {
    if (_rideRequests.isEmpty) return [];

    final pickups = <Map<String, double>>[];

    for (final ride in _rideRequests) {
      if (ride.pickup['geometry'] != null) {
        pickups.add({
          'lat': ride.pickup['geometry']['lat'].toDouble(),
          'lng': ride.pickup['geometry']['lng'].toDouble(),
        });
      }
    }

    return pickups;
  }

  // Clear data
  void clearData() {
    _currentRide = null;
    _rideRequests = [];
    _errorMessage = null;
    notifyListeners();
  }

  // Get ride request by passenger phone
  RideRequestModel? getRideRequestByPhone(String passengerPhone) {
    return _rideRequests
        .where((ride) => ride.passengerPhone == passengerPhone)
        .firstOrNull;
  }

  // Check if current user's ride is included
  bool isUserRideIncluded(String userPhone) {
    return _rideRequests.any((ride) => ride.passengerPhone == userPhone);
  }

  // Get driver information
  String get driverId => _currentRide?.allocatedDriver ?? '';

  // Get summary statistics
  Map<String, dynamic> getSummary() {
    return {
      'totalRides': _rideRequests.length,
      'status': _currentRide?.status ?? 'unknown',
      'hasStartLocation': _currentRide?.hasValidStartLocation ?? false,
      'driverId': driverId,
    };
  }
}
