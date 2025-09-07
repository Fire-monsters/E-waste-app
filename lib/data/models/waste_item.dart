// lib/data/models/waste_item.dart

class WasteItem {
  final String id;
  final String name;
  final String categoryId;
  final String description;
  final String imageUrl;
  final int points;
  final DateTime createdAt;

  WasteItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.imageUrl,
    required this.points,
    required this.createdAt,
  });

  factory WasteItem.fromJson(Map<String, dynamic> json) => WasteItem(
    id: json['id'].toString(),
    name: json['name'] ?? '',
    categoryId: json['category_id'].toString(),
    description: json['description'] ?? '',
    imageUrl: json['image_url'] ?? '',
    points: json['points'] ?? 0,
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'description': description,
    'image_url': imageUrl,
    'points': points,
    'created_at': createdAt.toIso8601String(),
  };
}
