// ignore_for_file: use_super_parameters

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/educational_content.dart';
import '../controllers/education_controller.dart';
import 'education_content_card.dart';
import '../pages/education_detail_screen.dart';

class EduContentBody extends StatelessWidget {
  final EducationController _educationController =
      Get.find<EducationController>();

  EduContentBody({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_educationController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (_educationController.educationalContent.isEmpty && !_educationController.isLoading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No education content available.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _educationController.loadEducationalData(),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      return _buildContent();
    });
  }

  Widget _buildContent() {
    final featuredContent = _educationController.getFeaturedContent();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'E-Waste Education',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildFeaturedSection(featuredContent),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton( 
              onPressed: () => Get.toNamed('/education'),
              child: const Text(
                'Learn More',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 16, fontWeight: FontWeight.w500),
              )           
            ),
            // TextButton(
            //   onPressed: () => Get.toNamed('/education'),
            //   child: const Text('View All'),
            // ),
            
          ],
        ),
      ],
    );
  }

  Widget _buildFeaturedSection(List<EducationalContent> featuredContent) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: featuredContent.length,
        itemBuilder: (context, index) {
          final content = featuredContent[index];
          return Container(
            width: 300,
            margin: const EdgeInsets.only(right: 16),
            child: EducationContentCard(
              content: content,
              onTap: () => _navigateToDetail(content.id),
            ),
          );
        },
      ),
    );
  }


  void _navigateToDetail(String contentId) {
    Get.to(() => EducationDetailScreen(contentId: contentId));
  }
}
