import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class CollectionCenter {
  final String id;
  final String name;
  final String address;
  final String operatingHours;
  final GeoPoint location;

  const CollectionCenter({
    required this.id,
    required this.name,
    required this.address,
    required this.operatingHours,
    required this.location,
  });

  /// Creates an instance from a Firestore document snapshot.
  factory CollectionCenter.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw Exception("Collection center data is null!");
    }

    return CollectionCenter(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      operatingHours: data['operatingHours'] ?? 'N/A',
      location: data['location'] as GeoPoint? ?? const GeoPoint(0, 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'operatingHours': operatingHours,
      'location': location,
    };
  }

  String toJson() => json.encode(toMap());

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CollectionCenter &&
        other.id == id &&
        other.name == name &&
        other.address == address &&
        other.operatingHours == operatingHours &&
        other.location == location;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        address.hashCode ^
        operatingHours.hashCode ^
        location.hashCode;
  }
}