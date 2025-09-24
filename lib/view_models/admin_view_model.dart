import 'package:flutter/material.dart';
import '../models/ride_request_model.dart';
import '../services/firebase_service.dart';

class AdminViewModel extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  List<RideRequestModel> _rideRequests = [];
  final Map<String, String> _passengerNames = {}; // Cache passenger names
  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _selectedDate;

  List<RideRequestModel> get rideRequests => _rideRequests;
  Map<String, String> get passengerNames => _passengerNames;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get selectedDate => _selectedDate;

  // Load all ride requests
  Future<void> loadAllRideRequests() async {
    _isLoading = true;
    _errorMessage = null;
    _selectedDate = null;
    notifyListeners();

    try {
      _rideRequests = await _firebaseService.getAllRideRequests();
      await _loadPassengerNames();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Error loading ride requests: ${e.toString()}';
      print('Error loading ride requests: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load ride requests by date
  Future<void> loadRideRequestsByDate(DateTime selectedDate) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedDate = selectedDate;
    notifyListeners();

    try {
      _rideRequests =
          await _firebaseService.getRideRequestsByDate(selectedDate);
      await _loadPassengerNames();
      _errorMessage = null;
    } catch (e) {
      _errorMessage =
          'Error loading ride requests for selected date: ${e.toString()}';
      print('Error loading ride requests by date: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load passenger names for all ride requests
  Future<void> _loadPassengerNames() async {
    final uniquePhones = _rideRequests
        .map((ride) => ride.passengerPhone)
        .toSet()
        .where((phone) => !_passengerNames.containsKey(phone))
        .toList();

    for (final phone in uniquePhones) {
      try {
        final name = await _firebaseService.getPassengerNameByPhone(phone);
        if (name != null) {
          _passengerNames[phone] = name;
        }
      } catch (e) {
        print('Error loading passenger name for $phone: $e');
      }
    }
  }

  // Clear date filter and load all requests
  Future<void> clearDateFilter() async {
    await loadAllRideRequests();
  }

  // Approve ride request
  Future<bool> approveRideRequest(String rideId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firebaseService.approveRideRequest(rideId);

      // Update local list
      final index = _rideRequests.indexWhere((ride) => ride.id == rideId);
      if (index != -1) {
        _rideRequests[index] = _rideRequests[index].copyWith(
          status: 'allocated',
          updatedAt: DateTime.now(),
        );
      }

      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = 'Error approving ride request: ${e.toString()}';
      print('Error approving ride request: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Reject ride request
  Future<bool> rejectRideRequest(String rideId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firebaseService.rejectRideRequest(rideId);

      // Update local list
      final index = _rideRequests.indexWhere((ride) => ride.id == rideId);
      if (index != -1) {
        _rideRequests[index] = _rideRequests[index].copyWith(
          status: 'rejected',
          updatedAt: DateTime.now(),
        );
      }

      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = 'Error rejecting ride request: ${e.toString()}';
      print('Error rejecting ride request: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Get ride requests by status
  List<RideRequestModel> getRideRequestsByStatus(String status) {
    return _rideRequests.where((ride) => ride.status == status).toList();
  }

  // Get statistics
  Map<String, int> getStatistics() {
    final stats = <String, int>{
      'total': _rideRequests.length,
      'pending': 0,
      'allocated': 0,
      'rejected': 0,
      'completed': 0,
      'cancelled': 0,
    };

    for (final ride in _rideRequests) {
      stats[ride.status] = (stats[ride.status] ?? 0) + 1;
    }

    return stats;
  }
}
