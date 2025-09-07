import 'package:get/get.dart';

import '../presentation/controllers/items_controller.dart';

import '../domain/repositories/ewaste_repository.dart';

class ItemsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ItemsController>(() => ItemsController(Get.find<EwasteRepository>()));
  }
}
