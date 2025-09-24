import 'package:cloud_firestore/cloud_firestore.dart';

class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String userType; // 'driver'
  final String? carNumber;
  final int? seatCount;
  final Map<String, double>? location; // {lat: double, lng: double}
  final String? adRidesId;
  final DateTime createdAt;
  final DateTime updatedAt;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.userType,
    this.carNumber,
    this.seatCount,
    this.location,
    this.adRidesId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DriverModel.fromMap(Map<String, dynamic> map) {
    return DriverModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      userType: map['userType'] ?? 'driver',
      carNumber: map['carNumber'],
      seatCount: map['seatCount'],
      location: map['location'] != null
          ? {
              'lat': (map['location']['lat'] as num).toDouble(),
              'lng': (map['location']['lng'] as num).toDouble(),
            }
          : null,
      adRidesId: map['adRidesId'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'userType': userType,
      'carNumber': carNumber,
      'seatCount': seatCount,
      'location': location,
      'adRidesId': adRidesId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? userType,
    String? carNumber,
    int? seatCount,
    Map<String, double>? location,
    String? adRidesId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      carNumber: carNumber ?? this.carNumber,
      seatCount: seatCount ?? this.seatCount,
      location: location ?? this.location,
      adRidesId: adRidesId ?? this.adRidesId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
