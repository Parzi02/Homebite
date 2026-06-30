import 'package:flutter/material.dart';
import '../models/order_model.dart';
import 'checkout.dart';
import '../services/cart_service.dart';

class CartPage extends StatefulWidget {
  // No longer need to pass items, we fetch from Service
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Color coffeeBrown = const Color(0xFF4B2E05);

  @override
  Widget build(BuildContext context) {
    // Listen to changes in the cart
    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: CartService.instance.cartNotifier,
      builder: (context, cartItems, child) {
        double totalPrice = cartItems.fold(
          0,
          (sum, item) => sum + (item['price'] as num).toDouble(),
        );

        return Scaffold(
          backgroundColor: const Color(0xFFF5E9DA),
          appBar: AppBar(
            backgroundColor: coffeeBrown,
            title: const Text(
              'Your Cart',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false, // Hide back button if in tab
          ),
          body: cartItems.isEmpty
              ? const Center(
                  child: Text(
                    'Your cart is empty!',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item = cartItems[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _buildImage(item['image'] ?? item['imageUrl']),
                              ),
                              title: Text(item['name']),
                              subtitle: Text('₹${item['price']}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  CartService.instance.removeFromCart(index);
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Total: ₹${totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: coffeeBrown,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              List<OrderItem> checkoutItems =
                                  cartItems.map((item) {
                                return OrderItem(
                                  foodId: item['id'] ?? 'unknown',
                                  name: item['name'],
                                  price: (item['price'] as num).toDouble(),
                                  quantity: 1,
                                  cookId: item['cookId'] ?? '',
                                  cookName: item['cook'] ?? 'Home Kitchen',
                                );
                              }).toList();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CheckoutPage(
                                    totalPrice: totalPrice,
                                    cartItems: checkoutItems,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Proceed to Checkout',
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  // Helper to handle images (copied from MenuPage/HomePage to ensure consistency)
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Image.asset('assets/images/paneer.jpeg', fit: BoxFit.cover);
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, color: Colors.grey)),
      );
    }
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey[300],
          child: const Icon(Icons.restaurant, color: Colors.grey)),
    );
  }
}

