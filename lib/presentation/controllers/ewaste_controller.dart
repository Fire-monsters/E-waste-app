import 'dart:async';
import 'package:e_waste_app/data/models/ewaste_request.dart';
import 'package:e_waste_app/data/remote/ewaste_service.dart';
import 'package:e_waste_app/exceptions.dart';
import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EWasteController extends GetxController {
  final EWasteService _eWasteService = Get.find<EWasteService>();
  final AuthController _authController = Get.find<AuthController>();

  final itemController = TextEditingController();
  final locationController = TextEditingController();

  final RxBool isLoading = false.obs;

  final Rx<List<EWasteRequest>> myRequests = Rx<List<EWasteRequest>>([]);
  final Rx<List<EWasteRequest>> recyclerRequests = Rx<List<EWasteRequest>>([]);

  List<EWasteRequest> get pendingRecyclerRequests =>
      recyclerRequests.value.where((r) => r.status == 'pending').toList();

  StreamSubscription? _myRequestsSubscription;
  StreamSubscription? _recyclerRequestsSubscription;

  @override
  void onInit() {
    super.onInit();
    // Listen to user changes to set up the correct data streams.
    ever(_authController.userState, (user) {
      _myRequestsSubscription?.cancel();
      _recyclerRequestsSubscription?.cancel();

      if (user != null) {
        // Bind stream for the user's own requests.
        _myRequestsSubscription = _eWasteService.myRequests(user.uid).listen((
          data,
        ) {
          myRequests.value = data;
        });

        // If the user is a recycler, also bind the stream for all requests.
        if (user.role == 'recycler') {
          _recyclerRequestsSubscription = _eWasteService
              .allRequestsForRecycler()
              .listen((data) => recyclerRequests.value = data);
        } else {
          recyclerRequests.value = [];
        }
      } else {
        // Clear lists if the user logs out.
        myRequests.value = [];
        recyclerRequests.value = [];
      }
    });
  }

  Future<void> createRequest() async {
    final user = _authController.user;
    if (user == null) {
      Get.snackbar("Error", "You must be logged in to create a request.");
      return;
    }

    if (itemController.text.isEmpty || locationController.text.isEmpty) {
      Get.snackbar("Input Error", "Please fill in all fields.");
      return;
    }

    isLoading.value = true;
    try {
      await _eWasteService.createRequest(
        itemController.text.trim(),
        locationController.text.trim(),
        user.uid,
      );
      Get.back(); // Close the creation dialog/page
      Get.snackbar(
        "Success",
        "Your request has been submitted.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } on EWasteException catch (e) {
      Get.snackbar(
        "Request Failed",
        e.message,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> completeRequest(String requestId) async {
    isLoading.value = true;
    try {
      await _eWasteService.completeRequest(requestId);
      Get.snackbar(
        "Success",
        "Request marked as complete.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } on EWasteException catch (e) {
      Get.snackbar(
        "Operation Failed",
        e.message,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    itemController.dispose();
    locationController.dispose();
    _myRequestsSubscription?.cancel();
    _recyclerRequestsSubscription?.cancel();
    super.onClose();
  }
}
