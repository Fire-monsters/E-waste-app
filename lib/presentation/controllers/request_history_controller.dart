import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/pickup_request.dart';


class RequestHistoryController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Observable variables
  var requests = <PickupRequest>[].obs;
  var filteredRequests = <PickupRequest>[].obs;
  var isLoading = true.obs;
  var selectedStatus = 'all'.obs;
  var searchQuery = ''.obs;

  // Text controllers
  final searchController = TextEditingController();

  // Status options for filtering
  final List<String> statusOptions = [
    'all',
    'pending',
    'confirmed',
    'in_progress',
    'completed',
    'cancelled',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserRequests();
    
    // Listen to search changes
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      _filterRequests();
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> _loadUserRequests() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      
      if (user == null) {
        throw 'User not authenticated';
      }

      // Listen to real-time updates
      _firestore
          .collection('pickup_requests')
          .where('userId', isEqualTo: user.uid)
          .snapshots()
          .listen(
        (snapshot) {
          requests.clear();
          for (var doc in snapshot.docs) {
            try {
              final request = PickupRequest.fromFirestore(doc);
              requests.add(request);
            } catch (e) {
              debugPrint('Error parsing request: $e');
            }
          }
          // Sort by createdAt in memory after fetching
          requests.sort((a, b) {
            final aDate = a.createdAt ?? DateTime(1970);
            final bDate = b.createdAt ?? DateTime(1970);
            return bDate.compareTo(aDate);
          });
          _filterRequests();
          isLoading.value = false;
        },
        onError: (error) {
          _handleError('Failed to load requests', error);
          isLoading.value = false;
        },
      );
    } catch (e) {
      _handleError('Failed to initialize request history', e);
      isLoading.value = false;
    }
  }

  void _filterRequests() {
    List<PickupRequest> filtered = List.from(requests);

    // Filter by status
    if (selectedStatus.value != 'all') {
      filtered = filtered
          .where((request) => request.status == selectedStatus.value)
          .toList();
    }

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered.where((request) {
        return request.itemName.toLowerCase().contains(query) ||
            request.itemCategory.toLowerCase().contains(query) ||
            request.pickupAddress.toLowerCase().contains(query);
      }).toList();
    }

    filteredRequests.value = filtered;
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    _filterRequests();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _filterRequests();
  }

  Future<void> refreshRequests() async {
    // The stream listener will automatically update the data
    // This method is for pull-to-refresh functionality
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> cancelRequest(String requestId) async {
    try {
      // Show confirmation dialog
      bool confirmed = await Get.dialog<bool>(
            AlertDialog(
              title: const Text('Cancel Request'),
              content: const Text(
                'Are you sure you want to cancel this pickup request? This action cannot be undone.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () => Get.back(result: true),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Yes, Cancel'),
                ),
              ],
            ),
          ) ??
          false;

      if (!confirmed) return;

      // Update request status to cancelled
      await _firestore.collection('pickup_requests').doc(requestId).update({
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
        'cancellationDate': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Request Cancelled',
        'Your pickup request has been cancelled successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      _handleError('Failed to cancel request', e);
    }
  }

  void viewRequestDetails(PickupRequest request) {
    Get.toNamed('/request-details', arguments: request);
  }

  String getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'orange';
      case 'confirmed':
        return 'blue';
      case 'in_progress':
        return 'purple';
      case 'completed':
        return 'green';
      case 'cancelled':
        return 'red';
      default:
        return 'grey';
    }
  }

  Color getStatusColorValue(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusDisplayText(String status) {
    switch (status.toLowerCase()) {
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

  bool canCancelRequest(PickupRequest request) {
    return request.status == 'pending' || request.status == 'confirmed';
  }

  void _handleError(String message, dynamic error) {
    debugPrint('RequestHistoryController Error: $message - $error');
    Future.delayed(Duration.zero, () {
      if (Get.isSnackbarOpen) return;
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    });
  }
}