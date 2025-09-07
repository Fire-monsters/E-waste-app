// lib/presentation/screens/home_screen.dart
// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/educational_content.dart';
import '../controllers/education_controller.dart';
import '../widgets/education_content_card.dart';
import '../pages/education_detail_screen.dart';

class EduContentScreen extends StatelessWidget {
  final EducationController _educationController =
      Get.find<EducationController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Waste Education'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _educationController.loadEducationalData(),
          ),
        ],
      ),
      body: Obx(() {
        if (_educationController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_educationController.educationalContent.isEmpty) {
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

        return _buildAllContent();
      }),
    );
  }
  
  Widget _buildAllContent() {
    final videos = _educationController.educationalContent
        .where((c) => c.type == ContentType.video)
        .toList();
    final articles = _educationController.educationalContent
        .where((c) => c.type == ContentType.article)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (videos.isNotEmpty) ..._buildSection('Videos (${videos.length})', videos),
          if (articles.isNotEmpty) ..._buildSection('Articles (${articles.length})', articles),
        ],
      ),
    );
  }
  
  List<Widget> _buildSection(String title, List<EducationalContent> content) {
    return [
      const SizedBox(height: 16),
      Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: content.length,
        itemBuilder: (context, index) {
          final item = content[index];
          return EducationContentCard(
            content: item,
            onTap: () => Get.to(() => EducationDetailScreen(contentId: item.id)),
          );
        },
      ),
      const SizedBox(height: 24),
    ];
  }
}
