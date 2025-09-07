import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart'
    show rootBundle; // For loading local JSON
import 'package:get/get.dart';

import '../../core/result.dart';
import '../../data/models/category.dart';

import '../../data/models/pickup_request.dart';
import '../../domain/repositories/ewaste_repository.dart';

class HomeController extends GetxController {
  final EwasteRepository repo;
  HomeController(this.repo);

  /// Reactive state variables
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final categories = <CategoryModel>[].obs;
  final activePickups = <PickupRequest>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();

    // In future: loadActivePickups();
  }

  /// Loads categories from local JSON first, then falls back to Firebase.
  Future<void> loadCategories() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // Try loading from local JSON first
      await _loadCategoriesFromLocal();
    } catch (e) {
      errorMessage.value = 'Failed to load local categories. Falling back to Firebase.';
      try {
        // If local loading fails, try fetching from Firebase
        final res = await repo.getCategories();
        if (res is Success<List<CategoryModel>>) {
          categories.assignAll(res.value);
        } else if (res is Failure<List<CategoryModel>>) {
          errorMessage.value = res.message;
          categories.clear(); // Ensure categories is empty on failure
        }
      } catch (firebaseError) {
        errorMessage.value = 'Failed to load categories from both local and Firebase.';
        categories.clear();
      }
    }

    isLoading.value = false;
  }

  /// Helper to load categories from local JSON file
  Future<void> _loadCategoriesFromLocal() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/mock_data/categories.json',
      );
      final List<dynamic> jsonData = json.decode(jsonString);
      final localCategories = jsonData
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      categories.assignAll(localCategories);
    } catch (e) {
      errorMessage.value = 'Failed to load local categories';
      debugPrint(e.toString());
      categories.clear(); // Ensure categories is empty on failure
    }
  }
}
