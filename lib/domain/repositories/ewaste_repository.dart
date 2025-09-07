// lib/domain/repositories/ewaste_repository.dart
import '../../../core/result.dart';
import '../../../data/models/category.dart';
import '../../../data/models/waste_item.dart';
import '../../../data/models/pickup_request.dart';

abstract class EwasteRepository {
  /// Fetches the list of e-waste categories.

  Future<Result<List<CategoryModel>>> getCategories();
  /// Fetches waste items for a specific category with pagination.
  Future<Result<List<WasteItem>>> getWasteItems({required String categoryId, int page, int limit});
  Future<Result<PickupRequest>> submitPickup(PickupRequest req);



}