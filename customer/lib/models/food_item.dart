import 'package:cloud_firestore/cloud_firestore.dart';

class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isAvailable;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isAvailable = true,
  });

  // 1. Convert Firebase Data -> Dart Object
  // We use this when reading from the database to show in the app
  factory FoodItem.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FoodItem(
      id: doc.id, // The document ID is essentially the "key"
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(), // Safe conversion to double
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? 'General',
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  // 2. Convert Dart Object -> Firebase Data
  // We use this when the Cook creates or updates a dish
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isAvailable': isAvailable,
    };
  }
}
