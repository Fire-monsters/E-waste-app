import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../controllers/home_controller.dart';
import 'category_chip.dart';

class CategoriesSection extends GetView<HomeController> {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 16.0, top: 8.0, bottom: 4.0),
          child: Text(
            'Waste Categories',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.errorMessage.value != null) {
            // return Center(child: Text('Error: ${controller.errorMessage.value}'));
            return const Center(
              child: Text('Error loading categories'));
          }
          if (controller.categories.isEmpty) {
            return const Center(child: Text('No categories'));
          }
          return SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemCount: controller.categories.length,
              itemBuilder: (context, index) {
                final category = controller.categories[index];
                return CategoryChip(
                  category: category,
                  onTap: () => Get.toNamed(
                    Routes.items, 
                    arguments: {'categoryId': category.id}
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}