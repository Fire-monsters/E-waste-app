// lib/data/services/education_api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../utils/constants.dart';

class EducationApiService extends GetxService {
  late final Dio _dio;

  @override
  void onInit() {
    super.onInit();
    _dio = Dio(BaseOptions(
      baseUrl: Constants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
    
    // Add interceptors for logging and error handling
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        debugPrint('Sending request to: ${options.path}');
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        debugPrint('Error occurred: ${e.message}');
        return handler.next(e);
      },
    ));
  }

  Future<Map<String, dynamic>> getEducationalContent() async {
    try {
      final response = await _dio.get('/api/education/content');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  dynamic _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw Exception('Connection timeout');
      case DioExceptionType.badResponse:
        switch (error.response?.statusCode) {
          case 400:
            throw Exception('Bad request');
          case 401:
            throw Exception('Unauthorized');
          case 403:
            throw Exception('Forbidden');
          case 404:
            throw Exception('Not found');
          case 500:
            throw Exception('Internal server error');
          default:
            throw Exception('Server error: ${error.response?.statusCode}');
        }
      case DioExceptionType.cancel:
        throw Exception('Request cancelled');
      case DioExceptionType.unknown:
      default:
        throw Exception('Network error: ${error.message}');
    }
  }
}