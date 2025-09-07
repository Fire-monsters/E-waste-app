// lib/infra/repositories/ewaste_repository_impl.dart
import '../../core/failures.dart';
import '../../core/result.dart';
import '../../data/models/category.dart';
import '../../data/models/waste_item.dart';
import '../../data/models/pickup_request.dart';
import '../../data/remote/ewaste_remote_data_source.dart';
import '../../domain/repositories/ewaste_repository.dart';

class EwasteRepositoryImpl implements EwasteRepository {
  final EwasteRemoteDataSource remote;
  EwasteRepositoryImpl(this.remote);

  @override
  Future<Result<List<CategoryModel>>> getCategories() async {
    try {
      final data = await remote.fetchCategories();
      return Success(data);
    } on AppFailure catch (e) {
      return Failure<List<CategoryModel>>(e.message, code: e.code);
    } catch (e) {
      return Failure<List<CategoryModel>>('Unexpected error: $e');
    }
  }

  @override
  Future<Result<List<WasteItem>>> getWasteItems({required String categoryId, int page = 1, int limit = 20}) async {
    try {
      final data = await remote.fetchItems(categoryId: categoryId, page: page, limit: limit);
      return Success(data);
    } on AppFailure catch (e) {
      return Failure<List<WasteItem>>(e.message, code: e.code);
    } catch (e) {
      return Failure<List<WasteItem>>('Unexpected error: $e');
    }
  }

  @override
  Future<Result<PickupRequest>> submitPickup(PickupRequest req) async {
    try {
      final created = await remote.createPickup(req);
      return Success(created);
    } on AppFailure catch (e) {
      return Failure<PickupRequest>(e.message, code: e.code);
    } catch (e) {
      return Failure<PickupRequest>('Unexpected error: $e');
    }
  }
}

