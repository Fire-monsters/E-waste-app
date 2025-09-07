// lib/data/remote/ewaste_remote_data_source.dart
import 'package:dio/dio.dart';
import 'api_client.dart';
import '../../core/failures.dart';
import '../models/category.dart';
import '../models/waste_item.dart';
import '../models/pickup_request.dart';


abstract class EwasteRemoteDataSource {
  Future<List<CategoryModel>> fetchCategories();
  Future<List<WasteItem>> fetchItems({required String categoryId, int page, int limit});
  Future<PickupRequest> createPickup(PickupRequest req);
}

class EwasteRemoteDataSourceImpl implements EwasteRemoteDataSource {
  final ApiClient client;
  EwasteRemoteDataSourceImpl(this.client);

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    try {
      final res = await client.get('/categories');
      final list = (res.data as List).map((e) => CategoryModel.fromJson(e)).toList();
      return list;
    } on DioException catch (e) {
      throw AppFailure(e.message ?? 'Failed to load categories', code: e.response?.statusCode);
    }
  }

  @override
  Future<List<WasteItem>> fetchItems({required String categoryId, int page = 1, int limit = 20}) async {
    try {
      final res = await client.get('/items', query: {
        'category_id': categoryId,
        'page': page,
        'limit': limit,
      });
      final list = (res.data as List).map((e) => WasteItem.fromJson(e)).toList();
      return list;
    } on DioException catch (e) {
      throw AppFailure(e.message ?? 'Failed to load items', code: e.response?.statusCode);
    }
  }

  @override
  Future<PickupRequest> createPickup(PickupRequest req) async {
    try {
      final res = await client.post('/pickups', data: req.toJson());
      return PickupRequest.fromJson(res.data);
    } on DioException catch (e) {
      throw AppFailure(e.message ?? 'Failed to create pickup', code: e.response?.statusCode);
    }
  }
}