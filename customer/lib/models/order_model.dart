import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String orderId;
  final String customerId;
  final String customerName;
  final double totalAmount;
  final String status; // e.g., 'pending', 'cooking', 'ready', 'delivered'
  final DateTime orderTime;
  final List<OrderItem> items;

  OrderModel({
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.totalAmount,
    required this.status,
    required this.orderTime,
    required this.items,
  });

  // 1. Convert Firebase Data -> Dart Object
  // Used by Cook to see incoming orders & Customer to see history
  factory OrderModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Convert the list of generic maps from Firebase into a list of OrderItems
    var list = data['items'] as List? ?? [];
    List<OrderItem> cartItems = list.map((i) => OrderItem.fromMap(i)).toList();

    return OrderModel(
      orderId: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? 'Guest',
      totalAmount: (data['total'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      // Handle Timestamp conversion safely
      orderTime: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: cartItems,
    );
  }

  // 2. Convert Dart Object -> Firebase Data
  // Used when Customer hits "Checkout"
  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'total': totalAmount,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(), // Let server set the time
      'items': items.map((x) => x.toMap()).toList(), // Convert list to JSON
    };
  }
}

// --- Helper Class for Items inside the Order ---
class OrderItem {
  final String foodId;
  final String name;
  final double price;
  final int quantity;
  final String cookId;
  final String cookName; // Added cookName

  OrderItem({
    required this.foodId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.cookId,
    required this.cookName, // Added cookName
  });

  // Helper to create object from Map
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      foodId: map['foodId'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? map['qty'] ?? 1, // Handle both keys
      cookId: map['cookId'] ?? '',
      cookName: map['cookName'] ?? 'Home Kitchen', // Added cookName
    );
  }

  // Helper to convert object to Map
  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'cookId': cookId,
      'cookName': cookName, // Added cookName
    };
  }
}
