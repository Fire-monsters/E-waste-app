// lib/domain/repositories/education_repository.dart
import '../../data/models/content_category.dart';
import '../../data/models/educational_content.dart';

abstract class EducationRepository {
  Future<List<EducationalContent>> getEducationalContent();
  Future<List<ContentCategory>> getCategories();
  Future<EducationalContent> getContentById(String id);
  Future<List<EducationalContent>> getContentByType(String type);
}