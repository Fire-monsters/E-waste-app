import 'package:e_waste_app/data/auth_service.dart';
import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
import 'package:get/get.dart';

class AuthBinding implements Bindings {
  @override
  void dependencies() {
    // Register the AuthService so it can be found by other classes
    Get.put(AuthService());
    
    // Register the AuthController as a dependency
    Get.lazyPut(() => AuthController());
  }
}