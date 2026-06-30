import 'package:flutter/material.dart';

class DishDetailsPage extends StatelessWidget {
  final Map<String, dynamic> dish;
  final Function(Map<String, dynamic>) addToCart;

  const DishDetailsPage({
    super.key,
    required this.dish,
    required this.addToCart,
  });

  // Helper to handle Network Images vs Assets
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

  @override
  Widget build(BuildContext context) {
    final Color coffeeBrown = const Color(0xFF4B2E05);
    final Color beige = const Color(0xFFF5E9DA);

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: Text(
          dish['name'] ?? 'Dish Details',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: dish['name'] ?? 'dish_image',
              child: SizedBox(
                width: double.infinity,
                height: 250,
                child: _buildImage(dish['image']),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish['name'] ?? 'Unknown Dish',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: coffeeBrown),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${dish['cuisine'] ?? 'General'} • ${dish['cook'] ?? 'Home Chef'}',
                    style: TextStyle(color: Colors.brown[400], fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber[700], size: 20),
                      const SizedBox(width: 4),
                      Text('${dish['rating'] ?? 4.5} / 5',
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Description",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    dish['desc'] ?? 'No description available.',
                    style: const TextStyle(
                        fontSize: 16, height: 1.5, color: Colors.black87),
                  ),

                  // Optional: Ingredients section if available
                  if (dish['ingredients'] != null &&
                      (dish['ingredients'] as List).isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      "Ingredients",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: (dish['ingredients'] as List).map((ingredient) {
                        return Chip(
                          label: Text(ingredient.toString()),
                          backgroundColor: Colors.white,
                          side: BorderSide(color: coffeeBrown.withOpacity(0.3)),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 30),

                  // Price and Add to Cart Row
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -5),
                        )
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Total Price",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                            Text('₹${dish['price']}',
                                style: const TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: coffeeBrown,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.add_shopping_cart,
                              color: Colors.white),
                          label: const Text(
                            'Add to Cart',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                          onPressed: () {
                            addToCart(dish);
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
