import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String phone;
  final String userType; // 'passenger' or 'driver'
  final String? carNumber;
  final int? seatCount;
  final Map<String, double>? location; // {lat: double, lng: double}
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.userType,
    this.carNumber,
    this.seatCount,
    this.location,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      userType: map['userType'] ?? '',
      carNumber: map['carNumber'],
      seatCount: map['seatCount'],
      location: map['location'] != null
          ? {
              'lat': (map['location']['lat'] as num).toDouble(),
              'lng': (map['location']['lng'] as num).toDouble(),
            }
          : null,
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
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? userType,
    String? carNumber,
    int? seatCount,
    Map<String, double>? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      carNumber: carNumber ?? this.carNumber,
      seatCount: seatCount ?? this.seatCount,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
