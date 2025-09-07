import 'dart:async';
import 'package:e_waste_app/data/models/app_user.dart';
import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
import 'package:e_waste_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Defer the auth check until after the first frame is rendered
    // This prevents blocking the UI thread during initial build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndNavigate();
    });
  }

  Future<void> _checkAuthAndNavigate() async {
    // Ensure the splash screen is shown for a minimum duration and
    // wait for the authentication state to be resolved.
    final authController = Get.find<AuthController>();

    // We use Future.wait to run the timer and auth check concurrently.
    // This ensures a minimum display time for the splash screen.
    final List<dynamic> results = await Future.wait([
      // This delay ensures your splash screen is visible for a minimum time.
      // You can reduce this value or remove the line entirely to make the app load faster.
      Future.delayed(const Duration(milliseconds: 500)),
      authController
          .userState
          .stream
          .first, // Correctly wait for the first auth state from the stream
    ]);

    final user = results[1] as EWasteUser?;

    // Navigate based on whether the user is logged in or not.
    if (user == null) {
      Get.offAllNamed(Routes.login);
    } else {
      Get.offAllNamed(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Get.offAllNamed(Routes.accSelection);
    });

    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.recycling_outlined, size: 100, color: Colors.green),
            SizedBox(height: 20),
            Text(
              'E-Waste App',
              style: TextStyle(
                color: Colors.green,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            ),
          ],
        ),
        // child: CircularProgressIndicator(

        //   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        // ),
      ),
    );
  }
}
