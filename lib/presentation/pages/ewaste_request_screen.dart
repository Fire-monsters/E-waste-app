// ignore_for_file: unused_import

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/request_controller.dart';

class EwasteRequestScreen extends StatelessWidget {
  const EwasteRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RequestController requestController = Get.find<RequestController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Waste Pickup Request'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pickup location info
            _buildLocationInfoCard(requestController),
            const SizedBox(height: 20),

            // Image section
            _buildImageSection(requestController),
            const SizedBox(height: 20),

            // Item details form
            _buildItemDetailsForm(requestController),
            const SizedBox(height: 20),

            // Submit button with progress
            _buildSubmitSection(requestController),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfoCard(RequestController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pickup Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Obx(() => Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.pickupAddress.value.isEmpty
                            ? 'No pickup address'
                            : controller.pickupAddress.value,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                )),
            const SizedBox(height: 8),
            Obx(() => Row(
                  children: [
                    const Icon(Icons.recycling, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.recyclingCenterAddress.value.isEmpty
                            ? 'No recycling center selected'
                            : controller.recyclingCenterAddress.value,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(RequestController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Item Photos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: controller.showImageSourceDialog,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add Photo'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.selectedImages.isEmpty) {
                return Container(
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_camera, size: 40, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          'Add photos of your e-waste item',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.selectedImages.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 120,
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              controller.selectedImages[index],
                              fit: BoxFit.cover,
                              width: 120,
                              height: 120,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => controller.removeImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildItemDetailsForm(RequestController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Item Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Item name
            TextFormField(
              controller: controller.itemNameController,
              decoration: const InputDecoration(
                labelText: 'Item Name *',
                hintText: 'e.g., Old iPhone 12',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Category dropdown
            const Text(
              'Category *',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Obx(() => DropdownButtonFormField<String>(
                  initialValue: controller.itemCategory.value.isEmpty 
                      ? null 
                      : controller.itemCategory.value,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select item category',
                  ),
                  items: controller.categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.selectCategory(value);
                    }
                  },
                )),
            const SizedBox(height: 16),

            // Item description
            TextFormField(
              controller: controller.itemDescriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Describe the condition, model, etc.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Special instructions
            TextFormField(
              controller: controller.specialInstructionsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Special Instructions (Optional)',
                hintText: 'Any special pickup requirements',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitSection(RequestController controller) {
    return Column(
      children: [
        Obx(() {
          if (controller.isSubmitting.value && controller.uploadProgress.value > 0) {
            return Column(
              children: [
                LinearProgressIndicator(
                  value: controller.uploadProgress.value,
                ),
                const SizedBox(height: 8),
                Text(
                  'Uploading images... ${(controller.uploadProgress.value * 100).toInt()}%',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
              ],
            );
          }
          return const SizedBox.shrink();
        }),

        Obx(() => ElevatedButton(
              onPressed: controller.isSubmitting.value
                  ? null
                  : controller.submitRequest,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: controller.isSubmitting.value
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Submitting Request...'),
                      ],
                    )
                  : const Text(
                      'Submit Pickup Request',
                      style: TextStyle(fontSize: 16),
                    ),
            )),

        const SizedBox(height: 16),
        
        Text(
          '* Required fields',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}