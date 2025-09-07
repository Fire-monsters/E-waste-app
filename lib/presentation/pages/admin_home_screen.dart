import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late Future<List<Pickup>> _pickupsFuture;

  @override
  void initState() {
    super.initState();
    _pickupsFuture = _loadPickups();
  }

  Future<List<Pickup>> _loadPickups() async {
    final String jsonString =
        await rootBundle.loadString('assets/mock_data/pickups.json');
    final List<dynamic> jsonResponse = json.decode(jsonString);
    return jsonResponse.map((pickup) => Pickup.fromJson(pickup)).toList();
  }

  void _confirmPickup(Pickup pickup) {
    setState(() {
      pickup.confirmed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: FutureBuilder<List<Pickup>>(
        future: _pickupsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No pickup requests.'));
          } else {
            final pickups = snapshot.data!;
            return ListView.builder(
              itemCount: pickups.length,
              itemBuilder: (context, index) {
                final pickup = pickups[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text('Pickup ID: ${pickup.id}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('User ID: ${pickup.userId}'),
                        Text('Address: ${pickup.pickupAddress}'),
                        Text('Pickup At: ${pickup.pickupAt}'),
                      ],
                    ),
                    trailing: pickup.confirmed
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : ElevatedButton(
                            onPressed: () => _confirmPickup(pickup),
                            child: const Text('Confirm'),
                          ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}

class Pickup {
  final String id;
  final String userId;
  final List<String> itemIds;
  final String pickupAddress;
  final String pickupAt;
  bool confirmed;

  Pickup({
    required this.id,
    required this.userId,
    required this.itemIds,
    required this.pickupAddress,
    required this.pickupAt,
    this.confirmed = false,
  });

  factory Pickup.fromJson(Map<String, dynamic> json) {
    return Pickup(
      id: json['id'],
      userId: json['user_id'],
      itemIds: List<String>.from(json['item_ids']),
      pickupAddress: json['pickup_address'],
      pickupAt: json['pickup_at'],
    );
  }
}