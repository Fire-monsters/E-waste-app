// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/request_history_controller.dart';

import '../../data/models/pickup_request.dart';

class RequestHistoryScreen extends StatelessWidget {
  const RequestHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RequestHistoryController controller = Get.find<RequestHistoryController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request History'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: controller.searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by item name, category, or address',
                    prefixIcon: const Icon(Icons.search),
                    // suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                    //     ? IconButton(
                    //         icon: const Icon(Icons.clear),
                    //         onPressed: controller.clearSearch,
                    //       )
                    //     : null),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Status filter chips
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.statusOptions.length,
                    itemBuilder: (context, index) {
                      final status = controller.statusOptions[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Obx(() => FilterChip(
                              label: Text(_getStatusDisplayText(status)),
                              selected: controller.selectedStatus.value == status,
                              onSelected: (selected) {
                                if (selected) {
                                  controller.filterByStatus(status);
                                }
                              },
                              selectedColor: Colors.green.withOpacity(0.3),
                            )),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.filteredRequests.isEmpty) {
          return _buildEmptyState(controller);
        }

        return RefreshIndicator(
          onRefresh: controller.refreshRequests,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.filteredRequests.length,
            itemBuilder: (context, index) {
              final request = controller.filteredRequests[index];
              return _buildRequestCard(request, controller);
            },
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState(RequestHistoryController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            controller.searchQuery.value.isNotEmpty || controller.selectedStatus.value != 'all'
                ? 'No requests match your filters'
                : 'No pickup requests yet',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            controller.searchQuery.value.isNotEmpty || controller.selectedStatus.value != 'all'
                ? 'Try adjusting your search or filters'
                : 'Schedule your first e-waste pickup',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          if (controller.searchQuery.value.isEmpty && controller.selectedStatus.value == 'all') ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed('/map-view'),
              icon: const Icon(Icons.add),
              label: const Text('Schedule Pickup'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRequestCard(PickupRequest request, RequestHistoryController controller) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => controller.viewRequestDetails(request),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status and date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      request.itemName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: controller.getStatusColorValue(request.status).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: controller.getStatusColorValue(request.status).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      controller.getStatusDisplayText(request.status),
                      style: TextStyle(
                        color: controller.getStatusColorValue(request.status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Category
              Text(
                request.itemCategory,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              
              // Pickup address
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      request.pickupAddress,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Request date
              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    request.createdAt != null
                        ? DateFormat('MMM dd, yyyy - hh:mm a').format(request.createdAt!)
                        : 'Unknown date',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Images preview
              if (request.imageUrls.isNotEmpty)
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: request.imageUrls.length > 3 ? 3 : request.imageUrls.length,
                    itemBuilder: (context, index) {
                      if (index == 2 && request.imageUrls.length > 3) {
                        return Container(
                          width: 60,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '+${request.imageUrls.length - 2}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      }
                      
                      return Container(
                        width: 60,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: NetworkImage(request.imageUrls[index]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              
              // Actions
              if (controller.canCancelRequest(request)) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => controller.cancelRequest(request.id),
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: const Text('Cancel'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusDisplayText(String status) {
    switch (status.toLowerCase()) {
      case 'all':
        return 'All';
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.toUpperCase();
    }
  }
}