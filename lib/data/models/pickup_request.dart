import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PickupRequest {
  final String id;
  final String userId;
  final String userEmail;
  final String itemName;
  final String itemDescription;
  final String itemCategory;
  final String specialInstructions;
  final List<String> imageUrls;
  final LatLng? pickupLocation;
  final String pickupAddress;
  final String recyclingCenterAddress;
  final String status;
  final DateTime? requestDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? cancellationDate;
  final DateTime? completionDate;
  final String? assignedToId;
  final String? assignedToName;
  final String? notes;

  PickupRequest({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.itemName,
    required this.itemDescription,
    required this.itemCategory,
    required this.specialInstructions,
    required this.imageUrls,
    this.pickupLocation,
    required this.pickupAddress,
    required this.recyclingCenterAddress,
    required this.status,
    this.requestDate,
    this.createdAt,
    this.updatedAt,
    this.cancellationDate,
    this.completionDate,
    this.assignedToId,
    this.assignedToName,
    this.notes,
  });

  factory PickupRequest.fromJson(Map<String, dynamic> json) {
    LatLng? location;
    if (json['pickupLocation'] != null) {
      final locationData = json['pickupLocation'] as Map<String, dynamic>;
      if (locationData['latitude'] != null && locationData['longitude'] != null) {
        location = LatLng(
          locationData['latitude'].toDouble(),
          locationData['longitude'].toDouble(),
        );
      }
    }

    return PickupRequest(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userEmail: json['userEmail'] ?? '',
      itemName: json['itemName'] ?? '',
      itemDescription: json['itemDescription'] ?? '',
      itemCategory: json['itemCategory'] ?? '',
      specialInstructions: json['specialInstructions'] ?? '',
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      pickupLocation: location,
      pickupAddress: json['pickupAddress'] ?? '',
      recyclingCenterAddress: json['recyclingCenterAddress'] ?? '',
      status: json['status'] ?? 'pending',
      requestDate: (json['requestDate'] as Timestamp?)?.toDate(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate(),
      cancellationDate: (json['cancellationDate'] as Timestamp?)?.toDate(),
      completionDate: (json['completionDate'] as Timestamp?)?.toDate(),
      assignedToId: json['assignedToId'],
      assignedToName: json['assignedToName'],
      notes: json['notes'],
    );
  }

  factory PickupRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    LatLng? location;
    if (data['pickupLocation'] != null) {
      final locationData = data['pickupLocation'] as Map<String, dynamic>;
      if (locationData['latitude'] != null && locationData['longitude'] != null) {
        location = LatLng(
          locationData['latitude'].toDouble(),
          locationData['longitude'].toDouble(),
        );
      }
    }

    return PickupRequest(
      id: doc.id,
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      itemName: data['itemName'] ?? '',
      itemDescription: data['itemDescription'] ?? '',
      itemCategory: data['itemCategory'] ?? '',
      specialInstructions: data['specialInstructions'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      pickupLocation: location,
      pickupAddress: data['pickupAddress'] ?? '',
      recyclingCenterAddress: data['recyclingCenterAddress'] ?? '',
      status: data['status'] ?? 'pending',
      requestDate: (data['requestDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      cancellationDate: (data['cancellationDate'] as Timestamp?)?.toDate(),
      completionDate: (data['completionDate'] as Timestamp?)?.toDate(),
      assignedToId: data['assignedToId'],
      assignedToName: data['assignedToName'],
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toJson() => toMap();

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'itemName': itemName,
      'itemDescription': itemDescription,
      'itemCategory': itemCategory,
      'specialInstructions': specialInstructions,
      'imageUrls': imageUrls,
      'pickupLocation': pickupLocation != null
          ? {
              'latitude': pickupLocation!.latitude,
              'longitude': pickupLocation!.longitude,
            }
          : null,
      'pickupAddress': pickupAddress,
      'recyclingCenterAddress': recyclingCenterAddress,
      'status': status,
      'requestDate': requestDate != null ? Timestamp.fromDate(requestDate!) : null,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'cancellationDate': cancellationDate != null ? Timestamp.fromDate(cancellationDate!) : null,
      'completionDate': completionDate != null ? Timestamp.fromDate(completionDate!) : null,
      'assignedToId': assignedToId,
      'assignedToName': assignedToName,
      'notes': notes,
    };
  }

  PickupRequest copyWith({
    String? id,
    String? userId,
    String? userEmail,
    String? itemName,
    String? itemDescription,
    String? itemCategory,
    String? specialInstructions,
    List<String>? imageUrls,
    LatLng? pickupLocation,
    String? pickupAddress,
    String? recyclingCenterAddress,
    String? status,
    DateTime? requestDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? cancellationDate,
    DateTime? completionDate,
    String? assignedToId,
    String? assignedToName,
    String? notes,
  }) {
    return PickupRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      itemName: itemName ?? this.itemName,
      itemDescription: itemDescription ?? this.itemDescription,
      itemCategory: itemCategory ?? this.itemCategory,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      imageUrls: imageUrls ?? this.imageUrls,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      recyclingCenterAddress: recyclingCenterAddress ?? this.recyclingCenterAddress,
      status: status ?? this.status,
      requestDate: requestDate ?? this.requestDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cancellationDate: cancellationDate ?? this.cancellationDate,
      completionDate: completionDate ?? this.completionDate,
      assignedToId: assignedToId ?? this.assignedToId,
      assignedToName: assignedToName ?? this.assignedToName,
      notes: notes ?? this.notes,
    );
  }
}