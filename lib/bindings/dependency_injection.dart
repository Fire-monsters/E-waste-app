// lib/core/dependency_injection.dart
import 'package:get/get.dart';

import '../data/education_api_service.dart';
import '../domain/repositories/education_repository.dart';
import '../infra/repositories/education_repository_impl.dart';
import '../presentation/controllers/education_controller.dart';



class AppDependencies {
  static Future<void> init() async {
    // Register API Service
    Get.put<EducationApiService>(EducationApiService(), permanent: true);
    
    // Register Repository
    Get.put<EducationRepository>(
      EducationRepositoryImpl(),
      permanent: true,
    );
    
    // Register Controllers 
    Get.lazyPut<EducationController>(
      () => EducationController(),
      fenix: true,
    );

    // In your dependency_injection.dart, add if using WebView:
    //Get.lazyPut(() => WebViewController(), fenix: true);
  }
}
