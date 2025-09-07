import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class MapController extends GetxController {
  GoogleMapController? googleMapController;
  
  // Observable variables
  var currentPosition = const LatLng(0.0, 0.0).obs;
  var markers = <Marker>{}.obs;
  var selectedPickupLocation = Rxn<LatLng>();
  var selectedRecyclingCenter = Rxn<Marker>();
  var pickupAddress = ''.obs;
  var recyclingCenterAddress = ''.obs;
  var isLoading = false.obs;
  var searchController = TextEditingController();
  
  // Modal bottom sheet state
  var showLocationSelection = true.obs;
  
  // Sample recycling centers (replace with actual data from Firebase)
  final List<Map<String, dynamic>> recyclingCenters = [
    {
      'id': 'rc1',
      'name': 'Green Tech Recycling Center',
      'position': const LatLng(0.3476, 32.5825),
      'address': 'Kampala Central, Uganda',
      'phone': '+256 700 123 456'
    },
    {
      'id': 'rc2',
      'name': 'EcoWaste Solutions',
      'position': const LatLng(0.3136, 32.5811),
      'address': 'Nakawa, Kampala, Uganda',
      'phone': '+256 701 234 567'
    },
    {
      'id': 'rc3',
      'name': 'Urban Recycling Hub',
      'position': const LatLng(0.3676, 32.6025),
      'address': 'Kololo, Kampala, Uganda',
      'phone': '+256 702 345 678'
    },
  ];

  @override
  void onInit() {
    super.onInit();
    _initializeMap();
  }

  @override
  void onClose() {
    googleMapController?.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> _initializeMap() async {
    try {
      isLoading.value = true;
      await _getCurrentLocation();
      _addRecyclingCenterMarkers();
    } catch (e) {
      _handleError('Failed to initialize map', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check and request location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied';
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      currentPosition.value = LatLng(position.latitude, position.longitude);
      
      // Move camera to current location
      if (googleMapController != null) {
        await googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(currentPosition.value, 14.0),
        );
      }
    } catch (e) {
      // Fallback to Kampala coordinates
      currentPosition.value = const LatLng(0.3476, 32.5825);
      _handleError('Failed to get current location', e);
    }
  }

  void _addRecyclingCenterMarkers() {
    markers.clear();
    
    for (var center in recyclingCenters) {
      markers.add(
        Marker(
          markerId: MarkerId(center['id']),
          position: center['position'],
          infoWindow: InfoWindow(
            title: center['name'],
            snippet: center['address'],
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          onTap: () => _selectRecyclingCenter(center),
        ),
      );
    }
  }

  void _selectRecyclingCenter(Map<String, dynamic> center) {
    selectedRecyclingCenter.value = Marker(
      markerId: MarkerId(center['id']),
      position: center['position'],
      infoWindow: InfoWindow(
        title: center['name'],
        snippet: center['address'],
      ),
    );
    
    recyclingCenterAddress.value = center['address'];
    Get.snackbar(
      'Recycling Center Selected',
      center['name'],
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> useCurrentLocation() async {
    try {
      isLoading.value = true;
      await _getCurrentLocation();
      selectedPickupLocation.value = currentPosition.value;
      await _getAddressFromLatLng(currentPosition.value);
      showLocationSelection.value = false;
    } catch (e) {
      _handleError('Failed to get current location', e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchLocation(String query) async {
    if (query.isEmpty) return;
    
    try {
      isLoading.value = true;
      List<Location> locations = await locationFromAddress(query);
      
      if (locations.isNotEmpty) {
        Location location = locations.first;
        LatLng position = LatLng(location.latitude, location.longitude);
        
        selectedPickupLocation.value = position;
        pickupAddress.value = query;
        showLocationSelection.value = false;
        
        // Animate to selected location
        await googleMapController?.animateCamera(
          CameraUpdate.newLatLngZoom(position, 16.0),
        );
        
        // Add marker for pickup location
        _addPickupMarker(position);
      } else {
        Get.snackbar(
          'Location Not Found',
          'Please try a different search term',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      _handleError('Failed to search location', e);
    } finally {
      isLoading.value = false;
    }
  }

  void _addPickupMarker(LatLng position) {
    markers.removeWhere((marker) => marker.markerId.value == 'pickup');
    markers.add(
      Marker(
        markerId: const MarkerId('pickup'),
        position: position,
        infoWindow: const InfoWindow(
          title: 'Pickup Location',
          snippet: 'Your selected pickup location',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        pickupAddress.value = 
            '${place.street}, ${place.locality}, ${place.country}';
      }
    } catch (e) {
      pickupAddress.value = 'Unknown location';
    }
  }

  void onMapCreated(GoogleMapController controller) {
    googleMapController = controller;
    // Move to current location if available
    if (currentPosition.value != const LatLng(0.0, 0.0)) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(currentPosition.value, 14.0),
      );
    }
  }

  void resetSelection() {
    selectedPickupLocation.value = null;
    selectedRecyclingCenter.value = null;
    pickupAddress.value = '';
    recyclingCenterAddress.value = '';
    showLocationSelection.value = true;
    searchController.clear();
    
    // Remove pickup marker
    markers.removeWhere((marker) => marker.markerId.value == 'pickup');
  }

  bool get canContinue =>
      selectedPickupLocation.value != null && 
      selectedRecyclingCenter.value != null;

  void continueToRequestForm() {
    if (!canContinue) {
      Get.snackbar(
        'Incomplete Selection',
        'Please select both pickup location and recycling center',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // Navigate to request form with selected data
    Get.toNamed('/ewaste-request', arguments: {
      'pickupLocation': selectedPickupLocation.value,
      'pickupAddress': pickupAddress.value,
      'recyclingCenter': selectedRecyclingCenter.value,
      'recyclingCenterAddress': recyclingCenterAddress.value,
    });
  }

  void _handleError(String message, dynamic error) {
    debugPrint('MapController Error: $message - $error');
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red[500],
      colorText: Colors.white,
    );
  }
}
