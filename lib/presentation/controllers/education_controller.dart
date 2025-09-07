// lib/presentation/controllers/education_controller.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/models/educational_content.dart';
import '../../data/models/content_category.dart';

class EducationController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Observables
  final educationalContent = <EducationalContent>[].obs;
  final categories = <ContentCategory>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  /// Timeout duration for Firebase requests
  final Duration _timeout = const Duration(seconds: 2);

  @override
  void onInit() {
    super.onInit();
    loadEducationalData();
  }

  /// Loads educational content and categories (tries local JSON first, falls back to Firebase)
  Future<void> loadEducationalData() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // Try loading from local JSON first
      await _loadFromLocal();
    } catch (e) {
      errorMessage.value = 'Failed to load local data. Falling back to Firebase.';
      try {
        // If local loading fails, try Firebase
        await _loadFromFirebase();
      } catch (firebaseError) {
        errorMessage.value = 'Failed to load data from both local and Firebase.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Load educational content and categories from Firebase
  Future<void> _loadFromFirebase() async {
    final contentSnapshot = await _firestore.collection('educationContent').get().timeout(_timeout);
    final categorySnapshot = await _firestore.collection('contentCategories').get().timeout(_timeout);

    final firebaseContent = contentSnapshot.docs.map((doc) {
      final data = doc.data();
      return EducationalContent.fromJson({
        ...data,
        'id': doc.id,
      });
    }).toList();

    final firebaseCategories = categorySnapshot.docs.map((doc) {
      final data = doc.data();
      return ContentCategory.fromJson({
        ...data,
        'id': doc.id,
      });
    }).toList();

    educationalContent.assignAll(firebaseContent);
    categories.assignAll(firebaseCategories);
  }

  /// Load educational content and categories from local JSON
  Future<void> _loadFromLocal() async {
    try {
      // Load JSON string from assets
      final jsonString = await rootBundle.loadString('assets/mock_data/education_content.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Parse content
      final contentList = (jsonData['content'] as List<dynamic>)
          .map((e) => EducationalContent.fromJson(e as Map<String, dynamic>))
          .toList();

      // Parse categories
      final categoryList = (jsonData['categories'] as List<dynamic>)
          .map((e) => ContentCategory.fromJson(e as Map<String, dynamic>))
          .toList();

          educationalContent.assignAll(contentList);
          categories.assignAll(categoryList);
          
          // Debug logging
          debugPrint('Loaded ${contentList.length} educational content items:');
          for (var content in contentList) {
            debugPrint('  - ${content.title} (${content.type.toString().split('.').last})');
          }
    } catch (e) {
      errorMessage.value = 'Failed to load local data: $e';
    }
  }

  /// Get a single piece of content by ID
  EducationalContent getContentById(String id) {
    return educationalContent.firstWhere(
      (content) => content.id == id,
      orElse: () => throw Exception('Content not found'),
    );
  }

  /// Get featured content
  List<EducationalContent> getFeaturedContent() {
    if (educationalContent.isEmpty) return [];
    
    // Get a mix of videos and articles for featured content
    final videos = educationalContent.where((c) => c.type == ContentType.video).toList();
    final articles = educationalContent.where((c) => c.type == ContentType.article).toList();
    
    List<EducationalContent> featured = [];
    
    // Add first video if available
    if (videos.isNotEmpty) featured.add(videos.first);
    
    // Add first article if available  
    if (articles.isNotEmpty) featured.add(articles.first);
    
    // Add one more item (video or article) to make 3 total
    if (featured.length < 3) {
      final remaining = educationalContent.where((c) => !featured.contains(c)).toList();
      if (remaining.isNotEmpty) featured.add(remaining.first);
    }
    
    debugPrint('Featured content: ${featured.map((c) => '${c.title} (${c.type.toString().split('.').last})').join(', ')}');
    
    return featured;
  }
}
