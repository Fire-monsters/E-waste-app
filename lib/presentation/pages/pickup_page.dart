// lib/presentation/pages/pickup_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/pickup_controller.dart';
 
class PickupPage extends StatefulWidget {
  const PickupPage({super.key});
 
  @override
  State<PickupPage> createState() => _PickupPageState();
}
 
class _PickupPageState extends State<PickupPage> {
  // Find the GetX controller
  final PickupController controller = Get.find<PickupController>();
 
  // Create state variables for controllers and the date
  late final TextEditingController _addressCtrl;
  late final TextEditingController _itemIdsCtrl;
  DateTime? _when;
 
  @override
  void initState() {
    super.initState();
    // Initialize controllers here, so they are created only once.
    _addressCtrl = TextEditingController();
    _itemIdsCtrl = TextEditingController();
  }
 
  @override
  void dispose() {
    // Dispose of controllers to free up resources.
    _addressCtrl.dispose();
    _itemIdsCtrl.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Pickup')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Obx(() {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextFormField(
                  controller: _addressCtrl,
                  decoration: InputDecoration(
                    labelText: 'Pickup address',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _itemIdsCtrl,
                  decoration: InputDecoration(
                    labelText: 'Item IDs (comma-separated)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  _when == null
                      ? 'No date selected'
                      : _when!.toLocal().toString().split(' ')[0], // Show only date
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                    );
                    if (picked != null) {
                      setState(() {
                        _when = picked;
                      });
                    }
                  },
                  child: const Text(
                    'Pick date',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 20),
                if (controller.errorMessage.value != null)
                  Text(
                    'Error: ${controller.errorMessage.value}',
                    style: const TextStyle(color: Colors.red),
                  ),
                if (controller.successMessage.value != null)
                  Text(
                    controller.successMessage.value!,
                    style: const TextStyle(color: Colors.green),
                  ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    icon: controller.isSubmitting.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      controller.isSubmitting.value
                          ? 'Submitting...'
                          : 'Schedule',
                      style: const TextStyle(fontSize: 16),
                    ),
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () {
                            final addr = _addressCtrl.text.trim();
                            final ids = _itemIdsCtrl.text
                                .split(',')
                                .map((s) => s.trim())
                                .where((s) => s.isNotEmpty)
                                .toList();
                            if (addr.isEmpty || ids.isEmpty || _when == null) {
                              Get.snackbar(
                                'Missing info',
                                'Please fill all fields',
                              );
                              return;
                            }
                            controller.submitPickup(
                              userId: 'demo-user-123',
                              itemIds: ids,
                              address: addr,
                              pickupAt: _when!,
                            );
                          },
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
