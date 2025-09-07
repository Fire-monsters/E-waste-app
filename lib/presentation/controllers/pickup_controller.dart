// lib/presentation/controllers/pickup_controller.dart
import 'package:get/get.dart';
import '../../domain/repositories/ewaste_repository.dart';


// import '../../data/models/pickup_request.dart';
// import '../../core/result.dart';

class PickupController extends GetxController {
  final EwasteRepository repo;
  PickupController(this.repo);

  final isSubmitting = false.obs;
  final errorMessage = RxnString();
  final successMessage = RxnString();

  Future<void> submitPickup({
    required String userId,
    required List<String> itemIds,
    required String address,
    required DateTime pickupAt,
  }) async {
    isSubmitting.value = true;
    errorMessage.value = null;
    successMessage.value = null;

    // final req = PickupRequest(
    //   userId: userId,
    //   itemIds: itemIds,
    //   pickupAddress: address,
    //   pickupAt: pickupAt,
    // );

    // final res = await repo.submitPickup(req);
    // if (res is Success<PickupRequest>) {
    //   successMessage.value = 'Pickup scheduled!';
    // } else if (res is Failure<PickupRequest>) {
    //   errorMessage.value = res.message;
    // }

    // isSubmitting.value = false;
  }
}
