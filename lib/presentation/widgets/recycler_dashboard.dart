import 'package:e_waste_app/presentation/controllers/ewaste_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class RecyclerDashboard extends GetView<EWasteController> {
  const RecyclerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Use the new getter for pending requests
      final pendingRequests = controller.pendingRecyclerRequests;

      if (pendingRequests.isEmpty) {
        return const Center(child: Text('No pending requests available.'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: pendingRequests.length,
        itemBuilder: (context, index) {
          final request = pendingRequests[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              title: Text(
                request.item,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Location: ${request.location}\nCreated: ${DateFormat.yMd().add_jm().format(request.createdAt)}',
              ),
              trailing: Obx(
                () => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () => controller.completeRequest(request.id),
                  child: const Text('Complete'),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}