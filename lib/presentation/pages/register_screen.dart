import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../widgets/app_logo.dart';

class RegisterScreen extends GetView<AuthController> {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppLogo(),
              const SizedBox(height: 40),
              CustomTextField(
                hintText: "Full Name",
                controller: controller.nameController,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                hintText: "Email",
                controller: controller.emailController,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                hintText: "Password",
                isPassword: true,
                controller: controller.passwordController,
              ),
              const SizedBox(height: 30),
              Obx(() => CustomButton(
                    text: controller.isLoading.value ? "Registering..." : "Register",
                    onPressed: controller.isLoading.value ? null : controller.register,
                  )),
              const SizedBox(height: 20),
              Obx(() => CustomButton(
                    text: controller.isLoading.value ? "Registering..." : "Register as Admin",
                    onPressed: controller.isLoading.value ? null : () => controller.register(role: 'admin'),
                  )),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  // Go back to the login screen
                  Get.offNamed(Routes.login); // Use offNamed to prevent stacking pages
                },
                child: const Text("Already have an account? Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}