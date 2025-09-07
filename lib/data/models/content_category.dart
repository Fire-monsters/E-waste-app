// lib/data/models/content_category.dart
class ContentCategory {
  final String id;
  final String name;
  final String? description;
  // final String? icon;

  ContentCategory({
    required this.id,
    required this.name,
    this.description,
    // this.icon,
  });

  factory ContentCategory.fromJson(Map<String, dynamic> json) {
    return ContentCategory(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      // icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      // 'icon': icon,
    };
  }
}
      // 'title': title,
//      'description': description,
//       'type': type.toString().split('.').last,
//       'contentUrl': contentUrl,
//       'thumbnailUrl': thumbnailUrl,
//       'categoryIds': categoryIds,
//       'duration': duration?.inSeconds,
//       'author': author,
//       'publishDate': publishDate.toIso8601String(),
//       'difficultyLevel': difficultyLevel,
//     };
//   }
// }