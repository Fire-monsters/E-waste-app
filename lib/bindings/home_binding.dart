import 'package:e_waste_app/presentation/controllers/education_controller.dart';
import 'package:e_waste_app/presentation/controllers/ewaste_controller.dart';
import 'package:get/get.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EWasteController>(() => EWasteController()); // Corrected class name
    Get.lazyPut<EducationController>(() => EducationController());
  }
}
