import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';
import '../models/order_model.dart';

class DatabaseService {
  // Collection References
  // Using standard root collections.
  final CollectionReference _menuCollection =
      FirebaseFirestore.instance.collection('menu_items');
  final CollectionReference _ordersCollection =
      FirebaseFirestore.instance.collection('orders');

  // ==========================================
  // MENU OPERATIONS (For Customer & Cook)
  // ==========================================

  // 1. Get Menu Stream (Customer Browsing)
  Stream<List<FoodItem>> getMenuStream() {
    return _menuCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return FoodItem.fromSnapshot(doc);
      }).toList();
    });
  }

  // 2. Add Menu Item (Cook Dashboard)
  Future<void> addMenuItem(FoodItem item) async {
    // We use .add() to let Firebase generate a random ID,
    // or .doc(item.id).set() if we already generated an ID.
    // Here we use the map from the model.
    await _menuCollection.add(item.toMap());
  }

  // ==========================================
  // ORDER OPERATIONS (The Bridge)
  // ==========================================

  // 3. Place Order (Customer Checkout)
  // We pass the list of items directly here

  Future<void> placeOrder({
    required String userId,
    required String userName,
    required List<OrderItem> items,
    required double total,
  }) async {
    // 1. Group items by cookId
    Map<String, List<OrderItem>> ordersByCook = {};
    for (var item in items) {
      if (!ordersByCook.containsKey(item.cookId)) {
        ordersByCook[item.cookId] = [];
      }
      ordersByCook[item.cookId]!.add(item);
    }

    // 2. Create an order for each cook
    for (var entry in ordersByCook.entries) {
      String cookId = entry.key;
      List<OrderItem> cookItems = entry.value;

      // Calculate total for this specific sub-order
      double subTotal = cookItems.fold(
          0, (sum, item) => sum + (item.price * item.quantity));

      Map<String, dynamic> orderData = {
        'customerId': userId,
        'customerName': userName,
        'cookId': cookId, // CRITICAL: This allows the Cook App to filter!
        'items': cookItems.map((item) => item.toMap()).toList(),
        'total': subTotal,
        'status': 'pending', // Initial status
        'orderTime': FieldValue.serverTimestamp(),
      };

      await _ordersCollection.add(orderData);

      // --- NOTIFICATION: Order Placed ---
      try {
        await FirebaseFirestore.instance.collection('notifications').add({
          'userId': userId,
          'type': 'Order',
          'message': 'Order placed successfully! Waiting for cook confirmation.',
          'timestamp': FieldValue.serverTimestamp(),
          'read': false,
        });
      } catch (e) {
        print("Error sending notification: $e");
      }
    }
  }

  // 4. Get My Orders (Customer History)
  Stream<List<OrderModel>> getCustomerOrders(String userId) {
    return _ordersCollection
        .where('customerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromSnapshot(doc);
      }).toList();
    });
  }

  // 5. Get Incoming Orders (Cook Dashboard)
  Stream<List<OrderModel>> getIncomingOrders() {
    return _ordersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromSnapshot(doc);
      }).toList();
    });
  }

  // 6. Update Order Status (Cook Actions: Cooking -> Ready -> Delivered)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _ordersCollection.doc(orderId).update({
      'status': newStatus,
    });
  }
}
