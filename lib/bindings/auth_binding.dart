import 'package:get/get.dart';
import 'package:e_waste_app/data/auth_service.dart';
import 'package:e_waste_app/presentation/controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthService>(() => AuthService());
    Get.lazyPut<AuthController>(() => AuthController());
  }
}
