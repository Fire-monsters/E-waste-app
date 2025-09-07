// lib/data/remote/dio_client.dart
import 'package:dio/dio.dart';
import 'api_client.dart';

class DioClient implements ApiClient {
  final Dio _dio;
  //final String baseUrl = "http://192.168.1.95:5000"; // Replace with your actual base URL
  final String baseUrl = "http://10.7.0.67:5000";

  DioClient(String baseUrl, {String? authToken})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl, // Replace with your actual base URL
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: {
            if (authToken != null) 'Authorization': 'Bearer $authToken',
            'Content-Type': 'application/json',
          },
        )) {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  @override
  Future<Response> get(String path, {Map<String, dynamic>? query}) {
    return _dio.get(path, queryParameters: query);
  }

  @override
  Future<Response> post(String path, {data}) {
    return _dio.post(path, data: data);
  }
}

