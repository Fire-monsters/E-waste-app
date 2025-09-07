import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class EWasteRequest {
  final String id;
  final String item;
  final String location;
  final String userId;
  final String status;
  final DateTime createdAt;

  const EWasteRequest({
    required this.id,
    required this.item,
    required this.location,
    required this.userId,
    required this.status,
    required this.createdAt,
  });

  EWasteRequest copyWith({
    String? id,
    String? item,
    String? location,
    String? userId,
    String? status,
    DateTime? createdAt,
  }) {
    return EWasteRequest(
      id: id ?? this.id,
      item: item ?? this.item,
      location: location ?? this.location,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      // id is the document ID and not part of the document data
      'item': item,
      'location': location,
      'userId': userId,
      'status': status,
      // This will be handled by FieldValue.serverTimestamp() on creation
    };
  }

  /// Creates an instance from a Firestore document snapshot.
  factory EWasteRequest.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return EWasteRequest(
      id: doc.id,
      item: data['item'] ?? '',
      location: data['location'] ?? '',
      userId: data['userId'] ?? '',
      status: data['status'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory EWasteRequest.fromMap(Map<String, dynamic> map) {
    return EWasteRequest(
      id: map['id'] ?? '',
      item: map['item'] ?? '',
      location: map['location'] ?? '',
      userId: map['userId'] ?? '',
      status: map['status'] ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory EWasteRequest.fromJson(String source) =>
      EWasteRequest.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is EWasteRequest &&
        other.id == id &&
        other.item == item &&
        other.location == location &&
        other.userId == userId &&
        other.status == status &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      item.hashCode ^
      location.hashCode ^
      userId.hashCode ^
      status.hashCode ^
      createdAt.hashCode;
}
