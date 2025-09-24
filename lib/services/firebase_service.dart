import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/driver_model.dart';
import '../models/ride_request_model.dart';
import '../models/rides_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  // User authentication methods - passengers in users, drivers in drivers collection
  Future<UserModel?> loginUser(String phone, String password) async {
    try {
      // Check for admin login first
      if (phone == '0987654321' && password == 'admin001') {
        return UserModel(
          id: 'admin_001',
          name: 'Admin',
          phone: phone,
          userType: 'admin',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }

      // First try users collection for passengers
      final userQuery = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        final userData = userQuery.docs.first.data();
        return UserModel.fromMap({
          'id': userQuery.docs.first.id,
          'userType':
              'passenger', // Set as passenger since it's from users collection
          ...userData,
        });
      }

      // Then try drivers collection for drivers
      final driverQuery = await _firestore
          .collection('drivers')
          .where('phone', isEqualTo: phone)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (driverQuery.docs.isNotEmpty) {
        final userData = driverQuery.docs.first.data();
        // For drivers, we'll still return UserModel for compatibility
        // but the DriverModel should be used for driver-specific operations
        return UserModel.fromMap({
          'id': driverQuery.docs.first.id,
          'userType':
              'driver', // Set as driver since it's from drivers collection
          ...userData,
        });
      }

      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // Register new user - now uses separate collections
  Future<UserModel?> registerUser({
    required String name,
    required String phone,
    required String password,
    required String userType,
    String? carNumber,
  }) async {
    try {
      // Check if user already exists in both collections
      final phoneExistsInBoth = await phoneExists(phone);
      if (phoneExistsInBoth) {
        throw Exception('User with this phone number already exists');
      }

      // Create base user data
      final userData = {
        'name': name,
        'phone': phone,
        'password': password, // In production, this should be hashed
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add car number for drivers
      if (userType == 'driver' && carNumber != null) {
        userData['carNumber'] = carNumber;
      }

      // Add adRidesId for drivers (set to empty string by default)
      if (userType == 'driver') {
        userData['adRidesId'] = '';
      }

      // Add userType to userData
      userData['userType'] = userType;

      // Save to appropriate collection based on user type
      DocumentReference docRef;
      if (userType == 'driver') {
        // Save to drivers collection
        docRef = await _firestore.collection('drivers').add(userData);
      } else {
        // Save to users collection (passengers)
        docRef = await _firestore.collection('users').add(userData);
      }

      // Return the created user
      return UserModel(
        id: docRef.id,
        name: name,
        phone: phone,
        userType: userType,
        carNumber: carNumber,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('Registration error: $e');
      return null;
    }
  }

  // Check if phone number exists in either collection
  Future<bool> phoneExists(String phone) async {
    try {
      // Check users collection (passengers)
      final userQuery = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        return true;
      }

      // Check drivers collection
      final driverQuery = await _firestore
          .collection('drivers')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      return driverQuery.docs.isNotEmpty;
    } catch (e) {
      print('Error checking phone existence: $e');
      return false;
    }
  }

  // Get passenger by ID
  Future<UserModel?> getPassengerById(String passengerId) async {
    try {
      final doc = await _firestore.collection('users').doc(passengerId).get();
      if (doc.exists) {
        return UserModel.fromMap({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      print('Error getting passenger: $e');
      return null;
    }
  }

  // Get driver by ID
  Future<DriverModel?> getDriverById(String driverId) async {
    try {
      final doc = await _firestore.collection('drivers').doc(driverId).get();
      if (doc.exists) {
        return DriverModel.fromMap({
          'id': doc.id,
          'userType': 'driver',
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      print('Error getting driver: $e');
      return null;
    }
  }

  // Driver methods
  Future<void> saveDriverLocation(
      String driverId, double lat, double lng) async {
    try {
      await _firestore.collection('drivers').doc(driverId).set({
        'location': {
          'lat': lat,
          'lng': lng,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error saving driver location: $e');
      rethrow;
    }
  }

  Future<void> saveDriverDetails(
      String driverId, String carNumber, int seatCount,
      {double? lat, double? lng, String? adRidesId}) async {
    try {
      final data = {
        'carNumber': carNumber,
        'seatCount': seatCount,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add location if provided
      if (lat != null && lng != null) {
        data['location'] = {
          'lat': lat,
          'lng': lng,
        };
      }

      // Add adRidesId if provided
      if (adRidesId != null) {
        data['adRidesId'] = adRidesId;
      }

      await _firestore
          .collection('drivers')
          .doc(driverId)
          .set(data, SetOptions(merge: true));
    } catch (e) {
      print('Error saving driver details: $e');
      rethrow;
    }
  }

  // Ride request methods
  Future<String> createRideRequest(RideRequestModel rideRequest) async {
    try {
      final docRef = await _firestore.collection('rideRequests').add({
        'passengerPhone': rideRequest.passengerPhone,
        'userId': rideRequest.userId,
        'pickup': rideRequest.pickup,
        'dropoff': rideRequest.dropoff,
        'status': 'pending',
        'adRidesId': rideRequest.adRidesId ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error creating ride request: $e');
      rethrow;
    }
  }

  Future<List<RideRequestModel>> getPendingRideRequests() async {
    try {
      final querySnapshot = await _firestore
          .collection('rideRequests')
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RideRequestModel.fromMap({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      print('Error getting pending ride requests: $e');
      rethrow;
    }
  }

  // Get ride requests for a specific passenger
  Future<List<RideRequestModel>> getPassengerRideRequests(
      String passengerPhone) async {
    try {
      final querySnapshot = await _firestore
          .collection('rideRequests')
          .where('passengerPhone', isEqualTo: passengerPhone)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RideRequestModel.fromMap({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      print('Error getting passenger ride requests: $e');
      rethrow;
    }
  }

  // Get ride requests assigned to a specific driver
  Future<List<RideRequestModel>> getDriverRideRequests(String driverId) async {
    try {
      final querySnapshot = await _firestore
          .collection('rideRequests')
          .where('driverId', isEqualTo: driverId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RideRequestModel.fromMap({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      print('Error getting driver ride requests: $e');
      rethrow;
    }
  }

  Future<void> updateRideRequestStatus(String rideId, String status,
      {String? driverId, String? driverPhone}) async {
    try {
      final updateData = {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (driverId != null) {
        updateData['driverId'] = driverId;
      }
      if (driverPhone != null) {
        updateData['driverPhone'] = driverPhone;
      }

      await _firestore
          .collection('rideRequests')
          .doc(rideId)
          .update(updateData);
    } catch (e) {
      print('Error updating ride request status: $e');
      rethrow;
    }
  }

  // Admin methods
  Future<List<RideRequestModel>> getAllRideRequests() async {
    try {
      final querySnapshot = await _firestore
          .collection('rideRequests')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RideRequestModel.fromMap({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      print('Error getting all ride requests: $e');
      rethrow;
    }
  }

  Future<List<RideRequestModel>> getRideRequestsByDate(
      DateTime selectedDate) async {
    try {
      // Create start and end of the selected date
      final startOfDay =
          DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
      final endOfDay = DateTime(
          selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59);

      final querySnapshot = await _firestore
          .collection('rideRequests')
          .where('createdAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RideRequestModel.fromMap({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      print('Error getting ride requests by date: $e');
      rethrow;
    }
  }

  Future<String?> getPassengerNameByPhone(String phone) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final userData = querySnapshot.docs.first.data();
        return userData['name'] as String?;
      }
      return null;
    } catch (e) {
      print('Error getting passenger name: $e');
      return null;
    }
  }

  Future<void> approveRideRequest(String rideId) async {
    try {
      await updateRideRequestStatus(rideId, 'allocated');
    } catch (e) {
      print('Error approving ride request: $e');
      rethrow;
    }
  }

  Future<void> rejectRideRequest(String rideId) async {
    try {
      await updateRideRequestStatus(rideId, 'rejected');
    } catch (e) {
      print('Error rejecting ride request: $e');
      rethrow;
    }
  }

  // Stream for real-time updates
  Stream<QuerySnapshot> getRideRequestsStream() {
    return _firestore
        .collection('rideRequests')
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  // Rides collection methods
  Future<RidesModel?> getRidesByDriverId(String driverId) async {
    try {
      final querySnapshot = await _firestore
          .collection('rides')
          .where('allocated_driver', isEqualTo: driverId)
          .where('status', isEqualTo: 'allocated')
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final rideData = querySnapshot.docs.first.data();
        return RidesModel.fromMap({
          'id': querySnapshot.docs.first.id,
          ...rideData,
        });
      }
      return null;
    } catch (e) {
      print('Error getting rides by driver ID: $e');
      return null;
    }
  }

  Future<RidesModel?> getRidesByRideRequestId(String rideRequestId) async {
    try {
      final querySnapshot = await _firestore
          .collection('rides')
          .where('ride_ids', arrayContains: rideRequestId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final rideData = querySnapshot.docs.first.data();
        return RidesModel.fromMap({
          'id': querySnapshot.docs.first.id,
          ...rideData,
        });
      }
      return null;
    } catch (e) {
      print('Error getting rides by ride request ID: $e');
      return null;
    }
  }

  Future<List<RideRequestModel>> getRideRequestsByIds(
      List<String> rideIds) async {
    try {
      if (rideIds.isEmpty) return [];

      final List<RideRequestModel> rideRequests = [];

      // Firestore 'in' query supports up to 10 items, so we batch the requests
      for (int i = 0; i < rideIds.length; i += 10) {
        final batch = rideIds.skip(i).take(10).toList();
        final querySnapshot = await _firestore
            .collection('rideRequests')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        rideRequests
            .addAll(querySnapshot.docs.map((doc) => RideRequestModel.fromMap({
                  'id': doc.id,
                  ...doc.data(),
                })));
      }

      return rideRequests;
    } catch (e) {
      print('Error getting ride requests by IDs: $e');
      return [];
    }
  }

  Stream<QuerySnapshot> getRidesStreamByDriverId(String driverId) {
    return _firestore
        .collection('rides')
        .where('allocated_driver', isEqualTo: driverId)
        .snapshots();
  }

  // Migration method to add missing fields to existing ride requests
  Future<void> migrateRideRequests() async {
    try {
      print('Starting migration of ride requests...');

      // Get all ride requests that don't have userId or adRidesId fields
      final querySnapshot = await _firestore.collection('rideRequests').get();

      int updatedCount = 0;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        bool needsUpdate = false;
        Map<String, dynamic> updateData = {};

        // Add userId if missing
        if (!data.containsKey('userId')) {
          // Try to find userId by passengerPhone
          final userQuery = await _firestore
              .collection('users')
              .where('phone', isEqualTo: data['passengerPhone'])
              .limit(1)
              .get();

          if (userQuery.docs.isNotEmpty) {
            updateData['userId'] = userQuery.docs.first.id;
            needsUpdate = true;
          }
        }

        // Add adRidesId if missing (set to empty string for existing records)
        if (!data.containsKey('adRidesId')) {
          updateData['adRidesId'] = '';
          needsUpdate = true;
        }

        // Update the document if needed
        if (needsUpdate) {
          await _firestore
              .collection('rideRequests')
              .doc(doc.id)
              .update(updateData);
          updatedCount++;
          print('Updated ride request: ${doc.id}');
        }
      }

      print('Migration completed. Updated $updatedCount ride requests.');
    } catch (e) {
      print('Error during migration: $e');
      rethrow;
    }
  }

  // Method to create ride request with userId
  Future<String> createRideRequestWithUserId({
    required String passengerPhone,
    required String userId,
    required Map<String, dynamic> pickup,
    required Map<String, dynamic> dropoff,
    String? adRidesId,
  }) async {
    try {
      final rideRequest = RideRequestModel(
        id: '',
        passengerPhone: passengerPhone,
        userId: userId,
        pickup: pickup,
        dropoff: dropoff,
        status: 'pending',
        createdAt: DateTime.now(),
        adRidesId: adRidesId,
      );

      return await createRideRequest(rideRequest);
    } catch (e) {
      print('Error creating ride request with userId: $e');
      rethrow;
    }
  }

  // Method to create a ride (RidesModel) with adRidesId
  Future<String> createRide({
    required String allocatedDriver,
    required List<String> rideIds,
    required List<double> startLocation,
    required String status,
    String? adRidesId,
  }) async {
    try {
      final rideData = {
        'allocated_driver': allocatedDriver,
        'ride_ids': rideIds,
        'start_location': startLocation,
        'status': status,
        'adRidesId': adRidesId ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('rides').add(rideData);
      return docRef.id;
    } catch (e) {
      print('Error creating ride: $e');
      rethrow;
    }
  }

  // Method to update an existing ride with adRidesId
  Future<void> updateRideWithAdRidesId(String rideId, String adRidesId) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'adRidesId': adRidesId.isEmpty ? '' : adRidesId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating ride with adRidesId: $e');
      rethrow;
    }
  }

  // Method to update an existing driver with adRidesId
  Future<void> updateDriverWithAdRidesId(
      String driverId, String adRidesId) async {
    try {
      await _firestore.collection('drivers').doc(driverId).update({
        'adRidesId': adRidesId.isEmpty ? '' : adRidesId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating driver with adRidesId: $e');
      rethrow;
    }
  }

  // Method to migrate drivers from users collection to drivers collection
  Future<void> migrateDriversFromUsers() async {
    try {
      print(
          'Starting migration of drivers from users to drivers collection...');

      // Get all users with userType = 'driver'
      final usersQuery = await _firestore
          .collection('users')
          .where('userType', isEqualTo: 'driver')
          .get();

      int migratedCount = 0;

      for (var doc in usersQuery.docs) {
        final userData = doc.data();

        // Add adRidesId field for drivers (set to empty string by default)
        userData['adRidesId'] = '';

        // Create driver document in drivers collection
        await _firestore.collection('drivers').doc(doc.id).set(userData);

        // Delete from users collection
        await _firestore.collection('users').doc(doc.id).delete();

        migratedCount++;
        print('Migrated driver: ${doc.id} (${userData['name']})');
      }

      print('Driver migration completed. Migrated $migratedCount drivers.');
    } catch (e) {
      print('Error during driver migration: $e');
      rethrow;
    }
  }

  // Method to add adRidesId field to existing drivers
  Future<void> addAdRidesIdToExistingDrivers() async {
    try {
      print('Adding adRidesId field to existing drivers...');

      final driversQuery = await _firestore.collection('drivers').get();
      int updatedCount = 0;

      for (var doc in driversQuery.docs) {
        final data = doc.data();

        // Check if adRidesId field is missing
        if (!data.containsKey('adRidesId')) {
          await _firestore.collection('drivers').doc(doc.id).update({
            'adRidesId': '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          updatedCount++;
          print('Added adRidesId to driver: ${doc.id} (${data['name']})');
        }
      }

      print('Updated $updatedCount drivers with adRidesId field.');
    } catch (e) {
      print('Error adding adRidesId to drivers: $e');
      rethrow;
    }
  }
}
