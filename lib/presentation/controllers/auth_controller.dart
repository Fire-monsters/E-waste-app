import 'package:e_waste_app/data/models/app_user.dart';
import 'package:e_waste_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../data/auth_service.dart';
import '../../exceptions.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  final Rx<EWasteUser?> _user = Rx<EWasteUser?>(null);
  EWasteUser? get user => _user.value;
  Rx<EWasteUser?> get userState => _user;

  final RxBool isLoading = false.obs;
  final storage = GetStorage();

  @override
  void onReady() {
    super.onReady();
    Future.microtask(() {
      _user.bindStream(_authService.authStateChanges);

      ever(_user, (user) {
        if (Get.currentRoute != Routes.splash) {
          _setInitialScreen(user);
        }
      });
    });
  }

  /// Decides which screen to show after auth changes
  _setInitialScreen(EWasteUser? user) {
    if (user == null) {
      Get.offAllNamed(Routes.login);
    } else {
      // Check if the role is already assigned
      if (user.role.isEmpty) {
        Get.offAllNamed(Routes.accSelection);
      } else if (user.role == 'admin') {
        Get.offAllNamed(Routes.adminHome);
      } else {
        Get.offAllNamed(Routes.home);
      }
    }
  }

  /// Assign user role (Recycler/Recycling Center)
  Future<void> setUserRole(String role) async {
    if (user == null) return;

    try {
      isLoading.value = true;
      await _authService.updateUserRole(user!.uid, role); // Assuming updateUserRole is a method in AuthService
      storage.write('userRole', role); // optional local persistence
      Get.offAllNamed(Routes.home);
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to set role",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login() async {
    isLoading.value = true;
    try {
      await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } on AuthException catch (e) {
      Get.snackbar(
        "Login Failed",
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({String role = ''}) async {
    isLoading.value = true;
    try {
      await _authService.register(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        name: nameController.text.trim(),
        role: role, // empty role forces selection screen
      );
    } on AuthException catch (e) {
      Get.snackbar(
        "Registration Failed",
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateUserProfile(String name, String email) async {
    isLoading.value = true;
    try {
      await _authService.updateUserProfile(name, email);
      Get.snackbar(
        "Success",
        "Profile updated successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } on AuthException catch (e) {
      Get.snackbar(
        "Error",
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }
}
