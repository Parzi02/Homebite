import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus { pending, inProgress, readyForPickup, rejected, completed }

class FoodOrder {
  final String id;
  final List<OrderItem> items;
  final DateTime orderTime;
  final String customerName;
  OrderStatus status;
  final String specialInstructions;
  final int prepTime; // minutes
  final String? cookId; // Added to link to specific cook

  FoodOrder({
    required this.id,
    required this.items,
    required this.orderTime,
    required this.customerName,
    this.status = OrderStatus.pending,
    this.specialInstructions = '',
    this.prepTime = 10,
    this.cookId,
  });

  // Convert Firestore Map to Object
  factory FoodOrder.fromMap(Map<String, dynamic> map, String documentId) {
    return FoodOrder(
      id: documentId,
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList(),
      orderTime: map['orderTime'] is Timestamp
          ? (map['orderTime'] as Timestamp).toDate()
          : DateTime.tryParse(map['orderTime'].toString()) ?? DateTime.now(),
      customerName: map['customerName'] ?? 'Unknown Customer',
      status: OrderStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      specialInstructions: map['specialInstructions'] ?? '',
      prepTime: map['prepTime'] ?? 10,
      cookId: map['cookId'],
    );
  }

  // Convert Object to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'items': items.map((x) => x.toMap()).toList(),
      'orderTime': Timestamp.fromDate(orderTime),
      'customerName': customerName,
      'status': status.name,
      'specialInstructions': specialInstructions,
      'prepTime': prepTime,
      'cookId': cookId,
    };
  }

  // Helper to calculate total price
  double get totalPrice {
    return items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final String? specialInstructions;
  final String customizations;
  final double price;

  OrderItem({
    required this.name,
    this.quantity = 1,
    this.specialInstructions,
    this.customizations = '',
    this.price = 0.0,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 1,
      specialInstructions: map['specialInstructions'],
      customizations: map['customizations'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'specialInstructions': specialInstructions,
      'customizations': customizations,
      'price': price,
    };
  }
}
