import 'package:e_waste_app/presentation/controllers/ewaste_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class UserDashboard extends GetView<EWasteController> {
  const UserDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.myRequests.value.isEmpty) {
        return const Center(
          child: Text(
            'You have no active requests.\nTap the + button to create one!',
            textAlign: TextAlign.center,
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: controller.myRequests.value.length,
        itemBuilder: (context, index) {
          final request = controller.myRequests.value[index];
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
              trailing: Chip(
                label: Text(request.status),
                backgroundColor: request.status == 'completed'
                    ? Colors.green[100]
                    : Colors.orange[100],
              ),
            ),
          );
        },
      );
    });
  }
}