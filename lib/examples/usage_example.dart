import '../services/firebase_service.dart';
import '../scripts/migration_script.dart';
import '../view_models/passenger_view_model.dart';

/// Example usage of the new userId and adRidesId functionality
class UsageExample {
  final FirebaseService _firebaseService = FirebaseService();
  final PassengerViewModel _passengerViewModel = PassengerViewModel();
  final MigrationScript _migrationScript = MigrationScript();

  /// Example: Create a ride request with userId
  Future<void> createRideRequestWithUser() async {
    try {
      // Set pickup and dropoff locations
      _passengerViewModel.setPickupLocation({
        'name': 'Airport',
        'formattedAddress': 'Airport, Ahmedabad',
        'geometry': {'lat': 23.0763962, 'lng': 72.63099969999999},
        'placeId': 'ChIJhewEl06BXjkReqSbqeUA3ZA',
      });

      _passengerViewModel.setDropoffLocation({
        'name': 'Railway Station',
        'formattedAddress': 'Railway Station, Ahmedabad',
        'geometry': {'lat': 23.0240649, 'lng': 72.60021069999999},
        'placeId': 'ChIJZ5wwyzOEXjkR_G-X05dqab0',
      });

      // Create ride request with userId and adRidesId
      final success = await _passengerViewModel.createRideRequestWithUserId(
        passengerPhone: '8081335178',
        userId: 'user_123', // User ID from users collection
        adRidesId: 'ad_ride_456', // Additional ride ID
      );

      if (success) {
        print('✅ Ride request created successfully with userId and adRidesId');
      } else {
        print('❌ Failed to create ride request');
      }
    } catch (e) {
      print('Error creating ride request: $e');
    }
  }

  /// Example: Create a ride with adRidesId
  Future<void> createRideWithAdRidesId() async {
    try {
      final rideId = await _firebaseService.createRide(
        allocatedDriver: 'driver_123',
        rideIds: ['ride_request_1', 'ride_request_2'],
        startLocation: [23.0763962, 72.63099969999999],
        status: 'allocated',
        adRidesId: 'ad_ride_789',
      );

      print('✅ Ride created with ID: $rideId');
    } catch (e) {
      print('Error creating ride: $e');
    }
  }

  /// Example: Run migration to update existing documents
  Future<void> runMigration() async {
    try {
      // Check migration status first
      await _migrationScript.printMigrationReport();

      // Run migration
      await _migrationScript.runMigration();

      // Check status again
      await _migrationScript.printMigrationReport();
    } catch (e) {
      print('Error running migration: $e');
    }
  }

  /// Example: Update existing ride with adRidesId
  Future<void> updateExistingRide() async {
    try {
      await _firebaseService.updateRideWithAdRidesId(
        'existing_ride_id',
        'new_ad_ride_id',
      );
      print('✅ Ride updated with adRidesId');
    } catch (e) {
      print('Error updating ride: $e');
    }
  }
}

/// How to use in your app:
/// 
/// ```dart
/// void main() async {
///   final example = UsageExample();
///   
///   // Run migration first to update existing data
///   await example.runMigration();
///   
///   // Create new ride request with userId
///   await example.createRideRequestWithUser();
///   
///   // Create new ride with adRidesId
///   await example.createRideWithAdRidesId();
/// }
/// ```
