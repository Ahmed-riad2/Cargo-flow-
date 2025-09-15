import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cargo_flow/services/firestore_service.dart';

class EmployeeDashboardScreen extends StatefulWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  State<EmployeeDashboardScreen> createState() => _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  final List<String> _statusOptions = ['In Port', 'Ready for Delivery', 'Returned', 'Delivered'];

  void _showUpdateOrderDialog(Map<String, dynamic> order) {
    final _formKey = GlobalKey<FormState>();
    String selectedStatus = order['status'] ?? 'In Port';
    final _pickupDateController = TextEditingController(text: order['pickupDate'] ?? '');
    final _deliveryDateController = TextEditingController(text: order['deliveryDate'] ?? '');
    final _driverIdController = TextEditingController(text: order['driverId'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Order'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  items: _statusOptions.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedStatus = value!;
                  },
                  decoration: const InputDecoration(labelText: 'Status'),
                ),
                TextFormField(
                  controller: _pickupDateController,
                  decoration: const InputDecoration(labelText: 'Pickup Date'),
                ),
                TextFormField(
                  controller: _deliveryDateController,
                  decoration: const InputDecoration(labelText: 'Delivery Date'),
                ),
                TextFormField(
                  controller: _driverIdController,
                  decoration: const InputDecoration(labelText: 'Driver ID (to assign)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final updateData = <String, dynamic>{};
                if (selectedStatus != order['status']) updateData['status'] = selectedStatus;
                if (_pickupDateController.text.isNotEmpty) updateData['pickupDate'] = _pickupDateController.text;
                if (_deliveryDateController.text.isNotEmpty) updateData['deliveryDate'] = _deliveryDateController.text;
                if (updateData.isNotEmpty) {
                  await _firestoreService.updateOrder(order['orderId'], updateData);
                }
                if (_driverIdController.text.isNotEmpty) {
                  await _firestoreService.assignDriverToOrder(order['orderId'], _driverIdController.text);
                }
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order updated successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Dashboard'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getAllOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final orders = snapshot.data!.docs;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('OrderID')),
                DataColumn(label: Text('Customer')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('PickupDate')),
                DataColumn(label: Text('DeliveryDate')),
                DataColumn(label: Text('Actions')),
              ],
              rows: orders.map((doc) {
                final order = doc.data() as Map<String, dynamic>;
                return DataRow(cells: [
                  DataCell(Text(order['orderId'] ?? '')),
                  DataCell(
                    FutureBuilder<Map<String, dynamic>?>(
                      future: _firestoreService.getUserById(order['customerId'] ?? ''),
                      builder: (context, userSnapshot) {
                        if (userSnapshot.connectionState == ConnectionState.waiting) {
                          return const Text('Loading...');
                        }
                        return Text(userSnapshot.data?['name'] ?? 'Unknown');
                      },
                    ),
                  ),
                  DataCell(Text(order['status'] ?? '')),
                  DataCell(Text(order['pickupDate'] ?? '')),
                  DataCell(Text(order['deliveryDate'] ?? '')),
                  DataCell(
                    ElevatedButton(
                      onPressed: () => _showUpdateOrderDialog(order),
                      child: const Text('Update'),
                    ),
                  ),
                ]);
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
