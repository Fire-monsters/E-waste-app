// lib/data/models/educational_content.dart
enum ContentType { video, article }

class EducationalContent {
  final String id;
  final String title;
  final String description;
  final ContentType type;
  final String contentUrl;
  final String? thumbnailUrl;
  final List<String> categoryIds;
  final Duration? duration;
  final String? author;
  final DateTime publishDate;
  final String difficultyLevel;

  EducationalContent({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.contentUrl,
    this.thumbnailUrl,
    required this.categoryIds,
    this.duration,
    this.author,
    required this.publishDate,
    required this.difficultyLevel,
  });

  factory EducationalContent.fromJson(Map<String, dynamic> json) {
    return EducationalContent(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: _parseContentType(json['type']),
      contentUrl: json['contentUrl'],
      thumbnailUrl: json['thumbnailUrl'],
      categoryIds: List<String>.from(json['categoryIds']),
      duration: json['duration'] != null ? Duration(seconds: json['duration']) : null,
      author: json['author'],
      publishDate: DateTime.parse(json['publishDate']),
      difficultyLevel: json['difficultyLevel'],
    );
  }

  static ContentType _parseContentType(String type) {
    switch (type) {
      case 'video':
        return ContentType.video;
      case 'article':
        return ContentType.article;
      default:
        return ContentType.article;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.toString().split('.').last,
      'contentUrl': contentUrl,
      'thumbnailUrl': thumbnailUrl,
      'categoryIds': categoryIds,
      'duration': duration?.inSeconds,
      'author': author,
      'publishDate': publishDate.toIso8601String(),
      'difficultyLevel': difficultyLevel,
    };
  }
}