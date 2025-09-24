import 'package:cloud_firestore/cloud_firestore.dart';

class RideRequestModel {
  final String id;
  final String passengerPhone;
  final String? userId;
  final Map<String, dynamic> pickup;
  final Map<String, dynamic> dropoff;
  final String
      status; // 'pending', 'accepted', 'allocated', 'rejected', 'completed', 'cancelled'
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? driverId;
  final String? driverPhone;
  final String? adRidesId;

  RideRequestModel({
    required this.id,
    required this.passengerPhone,
    this.userId,
    required this.pickup,
    required this.dropoff,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.driverId,
    this.driverPhone,
    this.adRidesId,
  });

  factory RideRequestModel.fromMap(Map<String, dynamic> map) {
    return RideRequestModel(
      id: map['id'] ?? '',
      passengerPhone: map['passengerPhone'] ?? '',
      userId: map['userId'],
      pickup: Map<String, dynamic>.from(map['pickup'] ?? {}),
      dropoff: Map<String, dynamic>.from(map['dropoff'] ?? {}),
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      driverId: map['driverId'],
      driverPhone: map['driverPhone'],
      adRidesId: map['adRidesId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'passengerPhone': passengerPhone,
      'userId': userId,
      'pickup': pickup,
      'dropoff': dropoff,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'driverId': driverId,
      'driverPhone': driverPhone,
      'adRidesId': adRidesId,
    };
  }

  RideRequestModel copyWith({
    String? id,
    String? passengerPhone,
    String? userId,
    Map<String, dynamic>? pickup,
    Map<String, dynamic>? dropoff,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? driverId,
    String? driverPhone,
    String? adRidesId,
  }) {
    return RideRequestModel(
      id: id ?? this.id,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      userId: userId ?? this.userId,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      driverId: driverId ?? this.driverId,
      driverPhone: driverPhone ?? this.driverPhone,
      adRidesId: adRidesId ?? this.adRidesId,
    );
  }
}
