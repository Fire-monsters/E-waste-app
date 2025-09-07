import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../widgets/app_logo.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppLogo(),
                const SizedBox(height: 40),
                const Text(
                  'Welcome Back',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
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
                      text:
                          controller.isLoading.value ? "Logging in..." : "Login",
                      onPressed:
                          controller.isLoading.value ? null : controller.login,
                    )),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Get.toNamed(Routes.register);
                  },
                  child: const Text("Don’t have an account? Sign Up"),
                ),
              ],
            ),
          ),
      ),
    );
  }
}
