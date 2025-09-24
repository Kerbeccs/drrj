import 'package:cloud_firestore/cloud_firestore.dart';

class RidesModel {
  final String id;
  final String allocatedDriver;
  final List<String> rideIds;
  final List<double> startLocation; // [lat, lng]
  final String status;
  final String? adRidesId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RidesModel({
    required this.id,
    required this.allocatedDriver,
    required this.rideIds,
    required this.startLocation,
    required this.status,
    this.adRidesId,
    this.createdAt,
    this.updatedAt,
  });

  factory RidesModel.fromMap(Map<String, dynamic> map) {
    return RidesModel(
      id: map['id'] ?? '',
      allocatedDriver: map['allocated_driver'] ?? '',
      rideIds: List<String>.from(map['ride_ids'] ?? []),
      startLocation: List<double>.from(
          (map['start_location'] ?? []).map((e) => e.toDouble())),
      status: map['status'] ?? 'pending',
      adRidesId: map['adRidesId'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'allocated_driver': allocatedDriver,
      'ride_ids': rideIds,
      'start_location': startLocation,
      'status': status,
      'adRidesId': adRidesId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  RidesModel copyWith({
    String? id,
    String? allocatedDriver,
    List<String>? rideIds,
    List<double>? startLocation,
    String? status,
    String? adRidesId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RidesModel(
      id: id ?? this.id,
      allocatedDriver: allocatedDriver ?? this.allocatedDriver,
      rideIds: rideIds ?? this.rideIds,
      startLocation: startLocation ?? this.startLocation,
      status: status ?? this.status,
      adRidesId: adRidesId ?? this.adRidesId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper getters
  double get startLatitude => startLocation.isNotEmpty ? startLocation[0] : 0.0;
  double get startLongitude =>
      startLocation.length > 1 ? startLocation[1] : 0.0;

  bool get hasValidStartLocation => startLocation.length >= 2;
  bool get hasRideIds => rideIds.isNotEmpty;
}
