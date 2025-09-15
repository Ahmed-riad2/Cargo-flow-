import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cargo_flow/services/firestore_service.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  bool _isCreatingOrder = false;

  void _showCreateOrderDialog() {
    final _formKey = GlobalKey<FormState>();
    final _containerNumberController = TextEditingController();
    final _containerTypeController = TextEditingController();
    final _weightController = TextEditingController();
    final _portNameController = TextEditingController();
    final _warehouseNumberController = TextEditingController();
    final _warehouseLocationController = TextEditingController();
    final _googleDriveLinkController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Order'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _containerNumberController,
                  decoration: const InputDecoration(labelText: 'Container Number'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _containerTypeController,
                  decoration: const InputDecoration(labelText: 'Container Type'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _weightController,
                  decoration: const InputDecoration(labelText: 'Weight'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _portNameController,
                  decoration: const InputDecoration(labelText: 'Port Name'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _warehouseNumberController,
                  decoration: const InputDecoration(labelText: 'Warehouse Number'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _warehouseLocationController,
                  decoration: const InputDecoration(labelText: 'Warehouse Location'),
                  validator: (value) => value!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _googleDriveLinkController,
                  decoration: const InputDecoration(labelText: 'Google Drive Link (Optional)'),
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
            onPressed: _isCreatingOrder
                ? null
                : () async {
                    if (!_formKey.currentState!.validate()) return;
                    setState(() => _isCreatingOrder = true);
                    try {
                      final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';
                      await _firestoreService.createOrder({
                        'orderId': orderId,
                        'customerId': uid,
                        'containerNumber': _containerNumberController.text,
                        'containerType': _containerTypeController.text,
                        'weight': double.tryParse(_weightController.text) ?? 0.0,
                        'portName': _portNameController.text,
                        'warehouseNumber': _warehouseNumberController.text,
                        'warehouseLocation': _warehouseLocationController.text,
                        'googleDriveLink': _googleDriveLinkController.text.isEmpty ? null : _googleDriveLinkController.text,
                        'status': 'In Port',
                      });
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Order created successfully')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    } finally {
                      setState(() => _isCreatingOrder = false);
                    }
                  },
            child: _isCreatingOrder
                ? const CircularProgressIndicator()
                : const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Dashboard'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _showCreateOrderDialog,
              child: const Text('Create New Order'),
            ),
            const SizedBox(height: 20),
            const Text('My Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestoreService.getOrdersForCustomer(uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final orders = snapshot.data!.docs;
                  if (orders.isEmpty) {
                    return const Center(child: Text('No orders found'));
                  }
                  return ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index].data() as Map<String, dynamic>;
                      return Card(
                        child: ListTile(
                          title: Text('Container: ${order['containerNumber']}'),
                          subtitle: Text('Status: ${order['status']}'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
