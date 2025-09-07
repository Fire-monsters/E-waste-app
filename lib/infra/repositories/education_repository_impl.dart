// lib/data/repositories/education_repository_impl.dart
import 'package:get/get.dart';

import '../../data/education_api_service.dart';
import '../../data/models/content_category.dart';
import '../../data/models/educational_content.dart';
import '../../domain/repositories/education_repository.dart';

class EducationRepositoryImpl implements EducationRepository {
  final EducationApiService _apiService = Get.find<EducationApiService>();

  @override
  Future<List<EducationalContent>> getEducationalContent() async {
    try {
      final response = await _apiService.getEducationalContent();
      final List<dynamic> contentJson = response['educational_content'];
      return contentJson
          .map((json) => EducationalContent.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch educational content: $e');
    }
  }

  @override
  Future<List<ContentCategory>> getCategories() async {
    try {
      final response = await _apiService.getEducationalContent();
      final List<dynamic> categoriesJson = response['categories'];
      return categoriesJson
          .map((json) => ContentCategory.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  @override
  Future<EducationalContent> getContentById(String id) async {
    try {
      final allContent = await getEducationalContent();
      return allContent.firstWhere((content) => content.id == id);
    } catch (e) {
      throw Exception('Failed to find content with ID $id: $e');
    }
  }

  @override
  Future<List<EducationalContent>> getContentByType(String type) async {
    try {
      final allContent = await getEducationalContent();
      return allContent
          .where((content) => content.type.toString().split('.').last == type)
          .toList();
    } catch (e) {
      throw Exception('Failed to filter content by type $type: $e');
    }
  }
}