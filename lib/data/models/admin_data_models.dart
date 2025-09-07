// category.dart
class AdminCategory {
  final String id;
  final String name;
  final String icon;
  AdminCategory({required this.id, required this.name, required this.icon});
  factory AdminCategory.fromJson(Map<String, dynamic> json) => AdminCategory(
      id: json['id'], name: json['name'], icon: json['icon']);
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'icon': icon};
}

// item.dart
class AdminItem {
  final String id;
  final String name;
  final String categoryId;
  final String description;
  final int points;
  final int stock;
  AdminItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.points,
    required this.stock,
  });
  factory AdminItem.fromJson(Map<String, dynamic> json) => AdminItem(
      id: json['id'],
      name: json['name'],
      categoryId: json['category_id'],
      description: json['description'],
      points: json['points'],
      stock: json['stock']);
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category_id': categoryId,
        'description': description,
        'points': points,
        'stock': stock
      };
}

// pickup.dart
class AdminPickup {
  final String id;
  final String userId;
  final List<String> itemIds;
  final String pickupAddress;
  final DateTime pickupAt;
  final String status; // pending, assigned, completed
  AdminPickup({
    required this.id,
    required this.userId,
    required this.itemIds,
    required this.pickupAddress,
    required this.pickupAt,
    required this.status,
  });
  factory AdminPickup.fromJson(Map<String, dynamic> json) => AdminPickup(
      id: json['id'],
      userId: json['user_id'],
      itemIds: List<String>.from(json['item_ids']),
      pickupAddress: json['pickup_address'],
      pickupAt: DateTime.parse(json['pickup_at']),
      status: json['status']);
  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'item_ids': itemIds,
        'pickup_address': pickupAddress,
        'pickup_at': pickupAt.toIso8601String(),
        'status': status
      };
}

// dashboard.dart
class DashboardStats {
  final int totalPickups;
  final int totalPoints;
  final Map<String, int> categoryDistribution;
  DashboardStats({
    required this.totalPickups,
    required this.totalPoints,
    required this.categoryDistribution,
  });
  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
      totalPickups: json['total_pickups'],
      totalPoints: json['total_points'],
      categoryDistribution: Map<String, int>.from(json['category_distribution']));
}
