import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';
import 'package:cargo_flow/services/firestore_service.dart';
import 'package:cargo_flow/screens/auth/login_screen.dart';
import 'package:cargo_flow/widgets/custom_map_widget.dart';
import 'package:flutter_map/flutter_map.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final FirestoreService _firestoreService = FirestoreService();

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _containerNumberController = TextEditingController();
  String? _selectedContainerType;
  final _grossWeightController = TextEditingController();
  final _tareWeightController = TextEditingController();
  String? _selectedStatus;
  final _specialMarksController = TextEditingController();
  final _cargoDescriptionController = TextEditingController();
  final _numberOfPackagesController = TextEditingController();
  final _netWeightController = TextEditingController();
  final _billOfLadingController = TextEditingController();
  final _vesselVoyageController = TextEditingController();
  final _consigneeNameController = TextEditingController();
  final _consigneePhoneController = TextEditingController();
  final _consigneeAddressController = TextEditingController();
  LatLng? _pickupLocation;
  LatLng? _dropLocation;
  final _fileLinksController = TextEditingController();
  final _searchController = TextEditingController();
  final MapController _mapController = MapController();

  final List<String> _containerTypes = [
    '20ft Standard',
    '40ft Standard',
    '20ft High Cube',
    '40ft High Cube',
    '20ft Refrigerated',
    '40ft Refrigerated',
  ];

  final List<String> _statuses = ['Empty', 'Full'];

  @override
  void dispose() {
    _containerNumberController.dispose();
    _grossWeightController.dispose();
    _tareWeightController.dispose();
    _specialMarksController.dispose();
    _cargoDescriptionController.dispose();
    _numberOfPackagesController.dispose();
    _netWeightController.dispose();
    _billOfLadingController.dispose();
    _vesselVoyageController.dispose();
    _consigneeNameController.dispose();
    _consigneePhoneController.dispose();
    _consigneeAddressController.dispose();
    _fileLinksController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showCreateOrderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Order'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _containerNumberController,
                  decoration: const InputDecoration(labelText: 'Container Number'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter container number';
                    }
                    if (!FirestoreService.validateContainerNumber(value)) {
                      return 'Invalid container number (ISO 6346)';
                    }
                    return null;
                  },
                ),
                DropdownButtonFormField<String>(
                  value: _selectedContainerType,
                  decoration: const InputDecoration(labelText: 'Container Size & Type'),
                  items: _containerTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                  onChanged: (value) => setState(() => _selectedContainerType = value),
                  validator: (value) => value == null ? 'Please select container type' : null,
                ),
                TextFormField(
                  controller: _grossWeightController,
                  decoration: const InputDecoration(labelText: 'Gross Weight (kg)'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter gross weight';
                    if (double.tryParse(value) == null) return 'Invalid number';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _tareWeightController,
                  decoration: const InputDecoration(labelText: 'Tare Weight (kg)'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter tare weight';
                    if (double.tryParse(value) == null) return 'Invalid number';
                    return null;
                  },
                ),
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: _statuses.map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(),
                  onChanged: (value) => setState(() => _selectedStatus = value),
                  validator: (value) => value == null ? 'Please select status' : null,
                ),
                TextFormField(
                  controller: _specialMarksController,
                  decoration: const InputDecoration(labelText: 'Special Marks'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter special marks' : null,
                ),
                TextFormField(
                  controller: _cargoDescriptionController,
                  decoration: const InputDecoration(labelText: 'Cargo Description'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter cargo description' : null,
                ),
                TextFormField(
                  controller: _numberOfPackagesController,
                  decoration: const InputDecoration(labelText: 'Number of Packages'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter number of packages';
                    if (int.tryParse(value) == null) return 'Invalid number';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _netWeightController,
                  decoration: const InputDecoration(labelText: 'Net Weight (kg)'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter net weight';
                    if (double.tryParse(value) == null) return 'Invalid number';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _billOfLadingController,
                  decoration: const InputDecoration(labelText: 'Bill of Lading Number'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter bill of lading number' : null,
                ),
                TextFormField(
                  controller: _vesselVoyageController,
                  decoration: const InputDecoration(labelText: 'Vessel Voyage Number'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter vessel voyage number' : null,
                ),
                TextFormField(
                  controller: _consigneeNameController,
                  decoration: const InputDecoration(labelText: 'Consignee Name'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter consignee name' : null,
                ),
                TextFormField(
                  controller: _consigneePhoneController,
                  decoration: const InputDecoration(labelText: 'Consignee Phone'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter consignee phone' : null,
                ),
                TextFormField(
                  controller: _consigneeAddressController,
                  decoration: const InputDecoration(labelText: 'Consignee Address'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter consignee address' : null,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(_pickupLocation == null
                          ? 'Pickup Location: Not selected'
                          : 'Pickup: ${_pickupLocation!.latitude.toStringAsFixed(4)}, ${_pickupLocation!.longitude.toStringAsFixed(4)}'),
                    ),
                    ElevatedButton(
                      onPressed: () => _showMapDialog(true),
                      child: const Text('Select'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(_dropLocation == null
                          ? 'Drop Location: Not selected'
                          : 'Drop: ${_dropLocation!.latitude.toStringAsFixed(4)}, ${_dropLocation!.longitude.toStringAsFixed(4)}'),
                    ),
                    ElevatedButton(
                      onPressed: () => _showMapDialog(false),
                      child: const Text('Select'),
                    ),
                  ],
                ),
                TextFormField(
                  controller: _fileLinksController,
                  decoration: const InputDecoration(labelText: 'File Upload Links (Google Drive)'),
                  validator: (value) => value == null || value.isEmpty ? 'Please enter file links' : null,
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
            onPressed: _submitOrder,
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _showMapDialog(bool isPickup) {
    LatLng? selectedLocation;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isPickup ? 'Select Pickup Location' : 'Select Drop Location'),
        content: SizedBox(
          width: double.maxFinite,
          height: 500,
          child: CustomMapWidget(
            markers: [],
            onLocationSelected: (latLng) {
              selectedLocation = latLng;
            },
            mapController: _mapController,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (selectedLocation != null) {
                setState(() {
                  if (isPickup) {
                    _pickupLocation = selectedLocation;
                  } else {
                    _dropLocation = selectedLocation;
                  }
                });
              }
              Navigator.of(context).pop();
            },
            child: const Text('Select'),
          ),
        ],
      ),
    );
  }

  void _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickupLocation == null || _dropLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select pickup and drop locations')),
      );
      return;
    }
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    final orderData = {
      'orderId': 'order_${DateTime.now().millisecondsSinceEpoch}',
      'customerId': currentUser!.uid,
      'containerNumber': _containerNumberController.text,
      'containerType': _selectedContainerType,
      'grossWeight': double.parse(_grossWeightController.text),
      'tareWeight': double.parse(_tareWeightController.text),
      'status': 'Pending Review',
      'containerStatus': _selectedStatus,
      'specialMarks': _specialMarksController.text,
      'cargoDescription': _cargoDescriptionController.text,
      'numberOfPackages': int.parse(_numberOfPackagesController.text),
      'netWeight': double.parse(_netWeightController.text),
      'billOfLadingNumber': _billOfLadingController.text,
      'vesselVoyageNumber': _vesselVoyageController.text,
      'consigneeName': _consigneeNameController.text,
      'consigneePhone': _consigneePhoneController.text,
      'consigneeAddress': _consigneeAddressController.text,
      'pickupLat': _pickupLocation!.latitude,
      'pickupLng': _pickupLocation!.longitude,
      'dropLat': _dropLocation!.latitude,
      'dropLng': _dropLocation!.longitude,
      'fileLinks': _fileLinksController.text,
    };

    try {
      await _firestoreService.createOrder(orderData);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order created successfully')),
      );
      _clearForm();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create order: $e')),
      );
    }
  }

  void _clearForm() {
    _containerNumberController.clear();
    _selectedContainerType = null;
    _grossWeightController.clear();
    _tareWeightController.clear();
    _selectedStatus = null;
    _specialMarksController.clear();
    _cargoDescriptionController.clear();
    _numberOfPackagesController.clear();
    _netWeightController.clear();
    _billOfLadingController.clear();
    _vesselVoyageController.clear();
    _consigneeNameController.clear();
    _consigneePhoneController.clear();
    _consigneeAddressController.clear();
    _pickupLocation = null;
    _dropLocation = null;
    _fileLinksController.clear();
  }

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to sign out: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _logout,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getOrdersForCustomer(currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final orders = snapshot.data!.docs;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text('Container: ${order['containerNumber']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status: ${order['status']}'),
                      Text('Pickup: ${order['pickupLat']?.toStringAsFixed(4) ?? 'N/A'}, ${order['pickupLng']?.toStringAsFixed(4) ?? 'N/A'}'),
                      Text('Drop: ${order['dropLat']?.toStringAsFixed(4) ?? 'N/A'}, ${order['dropLng']?.toStringAsFixed(4) ?? 'N/A'}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateOrderDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
