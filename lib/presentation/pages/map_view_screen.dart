import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/map_controller.dart';

class MapViewScreen extends StatelessWidget {
  const MapViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MapController mapController = Get.find<MapController>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text('Schedule Pickup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: mapController.resetSelection,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Google Map
          Obx(() => GoogleMap(
                onMapCreated: mapController.onMapCreated,
                initialCameraPosition: CameraPosition(
                  target: mapController.currentPosition.value,
                  zoom: 14.0,
                ),
                markers: mapController.markers.toSet(),
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                compassEnabled: true,
                mapToolbarEnabled: false,
              )),
          
          // Loading indicator
          Obx(() => mapController.isLoading.value
              ? Container(
                  color: Colors.black26,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        foregroundColor: Colors.white,
        onPressed: () => _showLocationBottomSheet(context, mapController),
        child: const Icon(Icons.location_on),
      ),
    );
  }

  void _showLocationBottomSheet(BuildContext context, MapController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => Obx(() => controller.showLocationSelection.value
          ? _LocationSelectionSheet(controller: controller)
          : _ConfirmationSheet(controller: controller)),
    );
  }
}

class _LocationSelectionSheet extends StatelessWidget {
  final MapController controller;

  const _LocationSelectionSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.4,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          const Text(
            'Select Pickup Location',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Search field
          TextField(
            controller: controller.searchController,
            decoration: InputDecoration(
              hintText: 'Search for a location...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => controller.searchController.clear(),
              ),
            ),
            onSubmitted: controller.searchLocation,
          ),
          const SizedBox(height: 16),
          
          // Current location button
          Obx(() => ElevatedButton.icon(
                onPressed: controller.isLoading.value 
                    ? null 
                    : controller.useCurrentLocation,
                icon: controller.isLoading.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: const Text('Use Current Location'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )),
          const SizedBox(height: 16),
          
          // Search button
          ElevatedButton.icon(
            onPressed: () {
              if (controller.searchController.text.isNotEmpty) {
                controller.searchLocation(controller.searchController.text);
              }
            },
            icon: const Icon(Icons.search),
            label: const Text('Search Location'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          
          const Spacer(),
          
          // Cancel button
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _ConfirmationSheet extends StatelessWidget {
  final MapController controller;

  const _ConfirmationSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          const Text(
            'Confirm Pickup Details',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Pickup location card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Pickup Location',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() => Text(
                        controller.pickupAddress.value.isEmpty
                            ? 'No address available'
                            : controller.pickupAddress.value,
                        style: TextStyle(color: Colors.grey[600]),
                      )),
                ],
              ),
            ),
          ),
          
          // Recycling center card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.recycling, color: Colors.green),
                      SizedBox(width: 8),
                      Text(
                        'Recycling Center',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() => Text(
                        controller.recyclingCenterAddress.value.isEmpty
                            ? 'Please select a recycling center from the map'
                            : controller.recyclingCenterAddress.value,
                        style: TextStyle(color: Colors.grey[600]),
                      )),
                ],
              ),
            ),
          ),
          
          const Spacer(),
          
          // Continue button
          Obx(() => ElevatedButton(
                onPressed: controller.canContinue
                    ? () {
                        Navigator.pop(context);
                        controller.continueToRequestForm();
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 16),
                ),
              )),
          
          const SizedBox(height: 8),
          
          // Back button
          TextButton(
            onPressed: () {
              controller.showLocationSelection.value = true;
            },
            child: const Text('Back to Location Selection'),
          ),
          
          const SizedBox(height: 8),
          
          // Cancel button
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}