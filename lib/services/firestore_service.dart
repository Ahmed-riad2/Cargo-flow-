import 'package:cloud_firestore/cloud_firestore.dart';

/// Service class for managing Firestore operations across multiple collections.
class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Validates a container number using ISO 6346 check digit algorithm.
  static bool validateContainerNumber(String value) {
    if (value.length != 11) return false;
    // Check first 4 are uppercase letters
    for (int i = 0; i < 4; i++) {
      if (!RegExp(r'[A-Z]').hasMatch(value[i])) return false;
    }
    // Check next 6 are digits
    for (int i = 4; i < 10; i++) {
      if (!RegExp(r'[0-9]').hasMatch(value[i])) return false;
    }
    // Check last is digit
    if (!RegExp(r'[0-9]').hasMatch(value[10])) return false;
    // Compute check digit
    int sum = 0;
    for (int i = 0; i < 10; i++) {
      int val;
      if (i < 4) {
        val = value.codeUnitAt(i) - 'A'.codeUnitAt(0) + 10;
      } else {
        val = int.parse(value[i]);
      }
      sum += val * (1 << (9 - i));
    }
    int check = sum % 11;
    if (check == 10) check = 0;
    return check == int.parse(value[10]);
  }

  // Stream methods

  /// Stream of orders for a specific customer.
  Stream<QuerySnapshot> getOrdersForCustomer(String customerId) {
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .snapshots();
  }

  /// Stream of orders for a specific driver.
  Stream<QuerySnapshot> getOrdersForDriver(String driverId) {
    return _firestore
        .collection('orders')
        .where('driverId', isEqualTo: driverId)
        .snapshots();
  }

  /// Stream of all orders.
  Stream<QuerySnapshot> getAllOrders() {
    return _firestore.collection('orders').snapshots();
  }

  /// Stream of all users.
  Stream<QuerySnapshot> getAllUsers() {
    return _firestore.collection('users').snapshots();
  }

  // Users Collection Methods

  /// Retrieves a user document by UID.
  Future<Map<String, dynamic>?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error fetching user by ID $uid: $e');
      throw Exception('Failed to fetch user: $e');
    }
  }

  /// Updates a user document with the provided data.
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      print('Updated user $uid');
    } catch (e) {
      print('Error updating user $uid: $e');
      throw Exception('Failed to update user: $e');
    }
  }

  /// Deletes a user document.
  Future<void> deleteUser(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
      print('Deleted user $uid');
    } catch (e) {
      print('Error deleting user $uid: $e');
      throw Exception('Failed to delete user: $e');
    }
  }

  /// Updates the role of a user.
  Future<void> updateUserRole(String uid, String role) async {
    try {
      await _firestore.collection('users').doc(uid).update({'role': role});
      print('Updated role for user $uid to $role');
    } catch (e) {
      print('Error updating role for user $uid: $e');
      throw Exception('Failed to update user role: $e');
    }
  }

  // Orders Collection Methods

  /// Creates a new order document.
  Future<void> createOrder(Map<String, dynamic> orderData) async {
    try {
      final orderId = orderData['orderId'] as String;
      await _firestore.collection('orders').doc(orderId).set({
        ...orderData,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Created order $orderId');
    } catch (e) {
      print('Error creating order: $e');
      throw Exception('Failed to create order: $e');
    }
  }

  /// Retrieves an order document by orderId.
  Future<Map<String, dynamic>?> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error fetching order $orderId: $e');
      throw Exception('Failed to fetch order: $e');
    }
  }

  /// Updates an order document with the provided data.
  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('orders').doc(orderId).update(data);
      print('Updated order $orderId');
    } catch (e) {
      print('Error updating order $orderId: $e');
      throw Exception('Failed to update order: $e');
    }
  }

  /// Deletes an order document.
  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).delete();
      print('Deleted order $orderId');
    } catch (e) {
      print('Error deleting order $orderId: $e');
      throw Exception('Failed to delete order: $e');
    }
  }

  /// Assigns a driver to an order.
  Future<void> assignDriverToOrder(String orderId, String driverId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'driverId': driverId,
      });
      print('Assigned driver $driverId to order $orderId');
    } catch (e) {
      print('Error assigning driver to order $orderId: $e');
      throw Exception('Failed to assign driver: $e');
    }
  }

  /// Updates the status of an order.
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': status,
      });
      print('Updated status of order $orderId to $status');
    } catch (e) {
      print('Error updating order status $orderId: $e');
      throw Exception('Failed to update order status: $e');
    }
  }

  // Invoices Collection Methods

  /// Creates a new invoice document.
  Future<void> createInvoice(Map<String, dynamic> invoiceData) async {
    try {
      final invoiceId = invoiceData['invoiceId'] as String;
      await _firestore.collection('invoices').doc(invoiceId).set({
        ...invoiceData,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Created invoice $invoiceId');
    } catch (e) {
      print('Error creating invoice: $e');
      throw Exception('Failed to create invoice: $e');
    }
  }

  /// Retrieves an invoice document by invoiceId.
  Future<Map<String, dynamic>?> getInvoiceById(String invoiceId) async {
    try {
      final doc = await _firestore.collection('invoices').doc(invoiceId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error fetching invoice $invoiceId: $e');
      throw Exception('Failed to fetch invoice: $e');
    }
  }

  /// Updates an invoice document with the provided data.
  Future<void> updateInvoice(
    String invoiceId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('invoices').doc(invoiceId).update(data);
      print('Updated invoice $invoiceId');
    } catch (e) {
      print('Error updating invoice $invoiceId: $e');
      throw Exception('Failed to update invoice: $e');
    }
  }

  /// Deletes an invoice document.
  Future<void> deleteInvoice(String invoiceId) async {
    try {
      await _firestore.collection('invoices').doc(invoiceId).delete();
      print('Deleted invoice $invoiceId');
    } catch (e) {
      print('Error deleting invoice $invoiceId: $e');
      throw Exception('Failed to delete invoice: $e');
    }
  }

  /// Generates an invoice for an order with the given cost.
  Future<void> generateInvoice(String orderId, double cost) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }
      final customerId = order['customerId'] as String;
      final invoiceId =
          'inv_${orderId}_${DateTime.now().millisecondsSinceEpoch}';
      await createInvoice({
        'invoiceId': invoiceId,
        'customerId': customerId,
        'orderId': orderId,
        'transportationCost': cost,
        'status': 'unpaid',
      });
      print('Generated invoice $invoiceId for order $orderId');
    } catch (e) {
      print('Error generating invoice for order $orderId: $e');
      throw Exception('Failed to generate invoice: $e');
    }
  }

  // Notifications Collection Methods

  /// Creates a new notification document.
  Future<void> createNotification(Map<String, dynamic> notificationData) async {
    try {
      final notificationId = notificationData['notificationId'] as String;
      await _firestore.collection('notifications').doc(notificationId).set({
        ...notificationData,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Created notification $notificationId');
    } catch (e) {
      print('Error creating notification: $e');
      throw Exception('Failed to create notification: $e');
    }
  }

  /// Retrieves a stream of notifications for a user.
  Stream<QuerySnapshot> getNotificationsForUser(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Marks a notification as read.
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'read': true,
      });
      print('Marked notification $notificationId as read');
    } catch (e) {
      print('Error marking notification $notificationId as read: $e');
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  /// Deletes a notification document.
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
      print('Deleted notification $notificationId');
    } catch (e) {
      print('Error deleting notification $notificationId: $e');
      throw Exception('Failed to delete notification: $e');
    }
  }

  // Driver Locations Collection Methods

  /// Saves the driver's location to Firestore.
  Future<void> saveDriverLocation(
    String driverId,
    double latitude,
    double longitude,
  ) async {
    try {
      await _firestore.collection('driver_locations').doc(driverId).set({
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Saved location for driver $driverId');
    } catch (e) {
      print('Error saving driver location: $e');
      throw Exception('Failed to save driver location: $e');
    }
  }

  /// Stream of driver location for a specific driver.
  Stream<DocumentSnapshot> getDriverLocation(String driverId) {
    return _firestore.collection('driver_locations').doc(driverId).snapshots();
  }

  /// Stream of all drivers.
  Stream<QuerySnapshot> getAllDrivers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'driver')
        .snapshots();
  }
}
