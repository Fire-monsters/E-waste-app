//import 'package:e_waste_app/data/models/ewaste_request.dart';
import 'package:e_waste_app/presentation/controllers/auth_controller.dart';
import 'package:e_waste_app/presentation/controllers/ewaste_controller.dart';
// import 'package:e_waste_app/presentation/widgets/edu_content_body.dart';
// import 'package:e_waste_app/presentation/widgets/home/category_section.dart';
import 'package:e_waste_app/presentation/widgets/home/points_banner.dart';
import 'package:e_waste_app/presentation/widgets/recycler_dashboard.dart';

import 'package:e_waste_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/edu_content_body.dart';
import '../widgets/home/category_section.dart';

class HomeScreen extends GetView<EWasteController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the AuthController to get user details and logout functionality
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        automaticallyImplyLeading: false,
        foregroundColor: Colors.white,
        title: Obx(() => Text('Welcome, ${authController.user?.name ?? ''}')),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Implement notification functionality here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications')),
              );
            },
            tooltip: 'notifications',
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (BuildContext context) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                        child: Container(
                          height: 4.0,
                          width: 30,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Profile'),
                        onTap: () {
                          Get.toNamed(Routes.profile);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.settings),
                        title: const Text('Settings'),
                        onTap: () => Get.toNamed(Routes.settings),
                      ),
                      ListTile(
                        leading: const Icon(Icons.info),
                        title: const Text('About Us'),
                        onTap: () => Get.toNamed(Routes.aboutUs),
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Logout'),
                        onTap: () => authController.logout(),
                      ),
                    ],
                  );
                },
              );
            },
            tooltip: 'More Options',
          ),
        ],
      ),
      body: Obx(() {
        final user = authController.user;
        if (user == null) {
          // This should technically not be reached due to the auth guard,
          // but it's good practice for robustness.
          return const Center(child: CircularProgressIndicator());
        }

        // Display different UI based on user role
        return user.role == 'recycler'
            ? const RecyclerDashboard()
            : SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Points banner showing user's recycling points
                        const PointsBanner(),

                        // Categories section
                        const CategoriesSection(),

                        const SizedBox(height: 20),

                        // Educational content section
                        EduContentBody(),
                      ],
                    ),
                  ),
                ),
              );
      }),
      // Show FAB only for regular users to create requests
      floatingActionButton: Obx(
        () => authController.user?.role == 'user'
            ? FloatingActionButton.extended(
                
                onPressed: () => Get.toNamed(Routes.mapView),
                icon: const Icon(Icons.local_shipping),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                heroTag: 'schedulePickup',
                tooltip: 'Schedule Pickup',
                label: const Text('Schedule Pickup'),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
