import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RequestController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _imagePicker = ImagePicker();

  // Form controllers
  final itemNameController = TextEditingController();
  final itemDescriptionController = TextEditingController();
  final specialInstructionsController = TextEditingController();

  // Observable variables
  var selectedImages = <File>[].obs;
  var itemCategory = ''.obs;
  var isSubmitting = false.obs;
  var uploadProgress = 0.0.obs;

  // Pickup details (passed from map)
  var pickupLocation = Rxn<LatLng>();
  var pickupAddress = ''.obs;
  var recyclingCenterAddress = ''.obs;

  // Categories for e-waste
  final List<String> categories = [
    'Smartphones & Tablets',
    'Laptops & Computers',
    'TVs & Monitors',
    'Appliances',
    'Batteries',
    'Cables & Accessories',
    'Audio Equipment',
    'Gaming Consoles',
    'Other Electronics',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadPickupDetails();
  }

  @override
  void onClose() {
    itemNameController.dispose();
    itemDescriptionController.dispose();
    specialInstructionsController.dispose();
    super.onClose();
  }

  void _loadPickupDetails() {
    final arguments = Get.arguments;
    if (arguments != null) {
      pickupLocation.value = arguments['pickupLocation'] as LatLng?;
      pickupAddress.value = arguments['pickupAddress'] as String? ?? '';
      recyclingCenterAddress.value = arguments['recyclingCenterAddress'] as String? ?? '';
    }
  }

  Future<void> pickImage({ImageSource source = ImageSource.camera}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        selectedImages.add(File(image.path));
        Get.snackbar(
          'Image Added',
          'Image successfully added to your request',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      _handleError('Failed to pick image', e);
    }
  }

  Future<void> pickMultipleImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (images.isNotEmpty) {
        for (var image in images) {
          selectedImages.add(File(image.path));
        }
        Get.snackbar(
          'Images Added',
          '${images.length} image(s) successfully added',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      _handleError('Failed to pick images', e);
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  void selectCategory(String category) {
    itemCategory.value = category;
  }

  Future<void> submitRequest() async {
    if (!_validateForm()) return;

    try {
      isSubmitting.value = true;
      uploadProgress.value = 0.0;

      final user = _auth.currentUser;
      if (user == null) {
        throw 'User not authenticated';
      }

      // Upload images to Firebase Storage
      List<String> imageUrls = [];
      if (selectedImages.isNotEmpty) {
        imageUrls = await _uploadImages();
      }

      // Create request document
      final requestData = {
        'userId': user.uid,
        'userEmail': user.email,
        'itemName': itemNameController.text.trim(),
        'itemDescription': itemDescriptionController.text.trim(),
        'itemCategory': itemCategory.value,
        'specialInstructions': specialInstructionsController.text.trim(),
        'imageUrls': imageUrls,
        'pickupLocation': {
          'latitude': pickupLocation.value?.latitude,
          'longitude': pickupLocation.value?.longitude,
        },
        'pickupAddress': pickupAddress.value,
        'recyclingCenterAddress': recyclingCenterAddress.value,
        'status': 'pending',
        'requestDate': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add to Firestore
      await _firestore.collection('pickup_requests').add(requestData);

      Get.snackbar(
        'Request Submitted',
        'Your e-waste pickup request has been submitted successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Clear form and navigate back
      _resetForm();
      Get.offAllNamed('/home'); // Navigate to home and clear navigation stack

    } catch (e) {
      _handleError('Failed to submit request', e);
    } finally {
      isSubmitting.value = false;
      uploadProgress.value = 0.0;
    }
  }

  Future<List<String>> _uploadImages() async {
    List<String> imageUrls = [];
    
    for (int i = 0; i < selectedImages.length; i++) {
      try {
        final file = selectedImages[i];
        final fileName = 'ewaste_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final ref = _storage.ref().child('pickup_requests').child(fileName);

        // Upload file
        final uploadTask = ref.putFile(file);
        
        // Monitor upload progress
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          uploadProgress.value = (i + (snapshot.bytesTransferred / snapshot.totalBytes)) / selectedImages.length;
        });

        await uploadTask;
        final downloadUrl = await ref.getDownloadURL();
        imageUrls.add(downloadUrl);

      } catch (e) {
        debugPrint('Failed to upload image $i: $e');
        // Continue with other images even if one fails
      }
    }
    
    return imageUrls;
  }

  bool _validateForm() {
    if (itemNameController.text.trim().isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please enter the item name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (itemCategory.value.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please select an item category',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (selectedImages.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please add at least one image of the item',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (pickupLocation.value == null) {
      Get.snackbar(
        'Validation Error',
        'Pickup location is required',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    return true;
  }

  void _resetForm() {
    itemNameController.clear();
    itemDescriptionController.clear();
    specialInstructionsController.clear();
    selectedImages.clear();
    itemCategory.value = '';
    pickupLocation.value = null;
    pickupAddress.value = '';
    recyclingCenterAddress.value = '';
  }

  void _handleError(String message, dynamic error) {
    debugPrint('RequestController Error: $message - $error');
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red[500],
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  // Method to show image source selection dialog
  void showImageSourceDialog() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Image Source',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Get.back();
                pickImage(source: ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery (Single)'),
              onTap: () {
                Get.back();
                pickImage(source: ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery (Multiple)'),
              onTap: () {
                Get.back();
                pickMultipleImages();
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}