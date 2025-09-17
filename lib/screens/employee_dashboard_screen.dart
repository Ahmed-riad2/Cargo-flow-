import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'package:cargo_flow/services/firestore_service.dart';
import 'package:cargo_flow/screens/auth/login_screen.dart';
import 'package:cargo_flow/widgets/custom_map_widget.dart';
import 'package:flutter_map/flutter_map.dart';

class EmployeeDashboardScreen extends StatefulWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  State<EmployeeDashboardScreen> createState() => _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> with TickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Employee Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error signing out: $e')),
                    );
                  }
                }
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'New Orders'),
              Tab(text: 'Live Tracking'),
              Tab(text: 'Reports'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNewOrdersTab(),
            _buildLiveTrackingTab(),
            _buildReportsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildNewOrdersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestoreService.getAllOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final orders = snapshot.data!.docs.where((doc) {
          final order = doc.data() as Map<String, dynamic>;
          return order['status'] == 'Pending Review';
        }).toList();

        if (orders.isEmpty) {
          return const Center(child: Text('No new orders'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index].data() as Map<String, dynamic>;
            return Card(
              child: ListTile(
                title: Text('Order: ${order['orderId']}'),
                subtitle: Text('Container: ${order['containerNumber'] ?? 'N/A'}'),
                trailing: ElevatedButton(
                  onPressed: () => _showAssignDriverDialog(order['orderId']),
                  child: const Text('Assign Driver'),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLiveTrackingTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('driver_locations').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final locations = snapshot.data!.docs;
        final markers = locations.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final lat = data['latitude'] as double?;
          final lng = data['longitude'] as double?;
          if (lat != null && lng != null) {
            return Marker(
              point: LatLng(lat, lng),
              child: const Icon(
                Icons.location_on,
                color: Colors.blue,
                size: 40,
              ),
            );
          }
          return null;
        }).whereType<Marker>().toList();

        return CustomMapWidget(
          markers: markers,
          mapController: _mapController,
        );
      },
    );
  }

  Widget _buildReportsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestoreService.getAllOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final orders = snapshot.data!.docs;
        final statusCounts = <String, int>{};
        for (final doc in orders) {
          final order = doc.data() as Map<String, dynamic>;
          final status = order['status'] as String? ?? 'Unknown';
          statusCounts[status] = (statusCounts[status] ?? 0) + 1;
        }

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: statusCounts.entries.map((entry) {
            return ListTile(
              title: Text('${entry.key}: ${entry.value}'),
            );
          }).toList(),
        );
      },
    );
  }

  void _showAssignDriverDialog(String orderId) {
    String? selectedDriver;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Driver'),
        content: StreamBuilder<QuerySnapshot>(
          stream: _firestoreService.getAllDrivers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              return Text('Error loading drivers: ${snapshot.error}');
            }
            final drivers = snapshot.data!.docs;
            return DropdownButtonFormField<String>(
              items: drivers.map((doc) {
                final driver = doc.data() as Map<String, dynamic>;
                return DropdownMenuItem(
                  value: doc.id,
                  child: Text(driver['name'] ?? doc.id),
                );
              }).toList(),
              onChanged: (value) {
                selectedDriver = value;
              },
              decoration: const InputDecoration(labelText: 'Select Driver'),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (selectedDriver == null) return;
              try {
                await _firestoreService.updateOrder(orderId, {
                  'driverId': selectedDriver,
                  'status': 'Assigned',
                });
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Driver assigned successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }
}
