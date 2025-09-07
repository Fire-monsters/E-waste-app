

// lib/presentation/pages/pages_bindings.dart
import 'package:get/get.dart';

import '../data/education_api_service.dart';
import '../domain/repositories/education_repository.dart';
import '../infra/repositories/education_repository_impl.dart';
import '../presentation/controllers/home_controller.dart';
import '../presentation/controllers/items_controller.dart';
import '../presentation/controllers/map_controller.dart';
import '../presentation/controllers/pickup_controller.dart';

import '../data/remote/dio_client.dart' show DioClient;
import '../data/remote/ewaste_remote_data_source.dart'  show EwasteRemoteDataSource, EwasteRemoteDataSourceImpl;
import '../domain/repositories/ewaste_repository.dart' show EwasteRepository;
import '../infra/repositories/ewaste_repository_impl.dart' show EwasteRepositoryImpl;
import '../presentation/controllers/request_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // You can load token from secure storage if needed
    //Get.lazyPut(() => DioClient('http://10.7.0.67:5000')); // baseUrl
    Get.lazyPut(() => EwasteRemoteDataSource);
    Get.lazyPut<EwasteRemoteDataSource>(
        () => EwasteRemoteDataSourceImpl(Get.find<DioClient>()));
    Get.lazyPut<EwasteRepository>(
        () => EwasteRepositoryImpl(Get.find<EwasteRemoteDataSource>()));
    Get.lazyPut<EducationApiService>(() => EducationApiService());
    Get.lazyPut<EducationRepository>(() => EducationRepositoryImpl());
    // Controllers are bound per-page in each page's Binding (shown below), or you can bind here globally.
    Get.lazyPut(() => HomeController(Get.find<EwasteRepository>()));
  }
}

class ItemsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ItemsController(Get.find<EwasteRepository>()));
  }
}

class PickupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PickupController(Get.find<EwasteRepository>()));
  }
}

class MapBindings extends Bindings {
  @override
  void dependencies() {
    // Lazy put controllers that are only needed for the map feature
    Get.lazyPut<MapController>(() => MapController());
  }
}

class RequestBindings extends Bindings {
  @override
  void dependencies() {
    // Lazy put controllers for request feature
    Get.lazyPut<RequestController>(() => RequestController());
  }
}


