// lib/data/remote/api_client.dart
import 'package:dio/dio.dart';

abstract class ApiClient {

  Future<Response<dynamic>> get(
    String path, 
    {Map<String, dynamic>? query}
    );

  
  Future<Response<dynamic>> post(
    String path, {dynamic data}
    );
}
// This is an abstract class that defines the contract for API client implementations.
// It includes methods for making GET and POST requests, which can be implemented by any class that
// adheres to this interface. The methods return a Future of Response, allowing for asynchronous operations
// when making network requests.  
// Implementations of this interface can use different libraries or techniques to perform the actual HTTP requests.
// This allows for flexibility in how the API client is implemented, while still providing a consistent interface
// for the rest of the application to interact with.
// The ApiClient can be used to abstract away the details of the underlying HTTP client, making it easier to 
//switch out implementations or mock the client for testing purposes.
// This is useful for dependency injection and testing, as you can easily swap out the implementation without


