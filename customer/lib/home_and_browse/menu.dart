import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import '../cart_and_checkout/cart.dart';

import '../widgets/shared_drawer.dart'; // Import SharedDrawer
import '../services/cart_service.dart'; // Import CartService

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final Color coffeeBrown = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E9DA);

  // We replaced the hardcoded 'allDishes' with a live stream from Firebase.

  // Removed local cartItems, using CartService instead

  // Storing full dish objects for favorites to display them easily in the sheet
  final List<Map<String, dynamic>> favoriteDishesList = [];

  String selectedCuisine = 'All';
  String searchQuery = '';

  // 2. Helper to handle Network Images (from Cook App) vs Assets
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Image.asset('assets/images/paneer.jpeg',
          fit: BoxFit.cover); // Fallback
    }
    // Check if it's a URL (from Firebase Storage)
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, color: Colors.grey)),
      );
    }
    // Check if it's a local asset (from the hardcoded data)
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey[300],
          child: const Icon(Icons.restaurant, color: Colors.grey)),
    );
  }

  void addToCart(Map<String, dynamic> dish) {
    CartService.instance.addToCart(dish);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${dish['name']} added to cart!'),
        backgroundColor: coffeeBrown,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void toggleFavorite(Map<String, dynamic> dish) {
    setState(() {
      final index =
          favoriteDishesList.indexWhere((item) => item['id'] == dish['id']);
      if (index >= 0) {
        favoriteDishesList.removeAt(index);
      } else {
        favoriteDishesList.add(dish);
      }
    });
  }

  // 3. Updated Favorites Sheet to use the local list
  void showFavoritesSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: beige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: favoriteDishesList.isEmpty
              ? Center(
                  child: Text(
                    "No favorites yet 💔",
                    style: TextStyle(
                      fontSize: 18,
                      color: coffeeBrown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your Favorites ❤️",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: coffeeBrown,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: favoriteDishesList.length,
                        itemBuilder: (context, index) {
                          final dish = favoriteDishesList[index];
                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 50,
                                  height: 50,
                                  child: _buildImage(dish['image']),
                                ),
                              ),
                              title: Text(
                                dish['name'],
                                style: TextStyle(color: coffeeBrown),
                              ),
                              subtitle: Text('₹${dish['price']}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent),
                                onPressed: () {
                                  toggleFavorite(dish);
                                  Navigator.pop(context);
                                  showFavoritesSheet(); // Refresh sheet
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  void showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: beige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return ValueListenableBuilder<List<Map<String, dynamic>>>(
          valueListenable: CartService.instance.cartNotifier,
          builder: (context, cartItems, child) {
            if (cartItems.isEmpty) {
              return const Center(
                  child: Padding(
                padding: EdgeInsets.all(20),
                child: Text("Your cart is empty 🛒"),
              ));
            }

            final double total = cartItems.fold<double>(
                0, (sum, item) => sum + (item['price'] as num).toDouble());

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "Your Cart 🛍️",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return ListTile(
                          leading: SizedBox(
                              width: 50, child: _buildImage(item['image'])),
                          title: Text(item['name']),
                          subtitle: Text('₹${item['price']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () {
                              CartService.instance.removeFromCart(index);
                              // No need to setState or pop/push, ValueListenableBuilder handles it
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Text(
                    "Total: ₹${total.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Passing the cart to the actual CartPage to proceed
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const CartPage())); // No args needed
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: coffeeBrown,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 12)),
                    icon: const Icon(Icons.shopping_cart_checkout,
                        color: Colors.white),
                    label: const Text("Go to Cart",
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: const Text(
          'Home Bites Menu',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white),
            onPressed: showFavoritesSheet,
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            onPressed: showCartBottomSheet,
          ),
        ],
      ),
      drawer: const SharedDrawer(), // Use SharedDrawer
      floatingActionButton: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: CartService.instance.cartNotifier,
        builder: (context, cartItems, child) {
          return FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const CartPage()));
            },
            backgroundColor: coffeeBrown,
            icon: const Icon(Icons.shopping_bag, color: Colors.white),
            label: Text(
              '${cartItems.length} items',
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      ),
      body: Stack(
        children: [
          Image.asset(
            'assets/bg/bg1.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (c, o, s) => Container(color: beige),
          ),
          Container(color: beige.withOpacity(0.6)),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // --- Search Bar ---
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search dishes...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 10),

                // --- Filter Dropdown ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Cuisine:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    DropdownButton<String>(
                      value: selectedCuisine,
                      dropdownColor: Colors.white,
                      items: [
                        'All',
                        'Indian',
                        'Italian',
                        'Chinese',
                        'Japanese',
                        'General'
                      ]
                          .map((cuisine) => DropdownMenuItem(
                                value: cuisine,
                                child: Text(cuisine),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCuisine = value!;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // --- Live Data from Firebase ---
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    // 1. Fetch Online Cooks First
                    stream: FirebaseFirestore.instance
                        .collection('cooks')
                        .where('isOnline', isEqualTo: true)
                        .snapshots(),
                    builder: (context, cooksSnapshot) {
                      if (!cooksSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final onlineCookIds =
                          cooksSnapshot.data!.docs.map((doc) => doc.id).toSet();

                      // 2. Fetch Menu Items
                      return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collectionGroup('menu')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                                child: Text("Error: ${snapshot.error}"));
                          }
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          // 3. Convert Firestore Docs to List of Maps AND Filter
                          final allDocs = snapshot.data!.docs;
                          final List<Map<String, dynamic>> allDishes = [];

                          for (var doc in allDocs) {
                            final data = doc.data() as Map<String, dynamic>;
                            final cookId = data['cookId'];

                            // Client-side Availability Check
                            if (data['isAvailable'] == false) continue;

                            // Client-side Online Cook Check
                            if (!onlineCookIds.contains(cookId)) continue;

                            // Normalize keys to match your existing UI code
                            allDishes.add({
                              'id': doc.id,
                              'name': data['name'] ?? 'Unknown Dish',
                              'price': data['price'] ?? 0,
                              'image': data['imageUrl'] ??
                                  data['image'] ??
                                  '', // Handle both keys
                              'desc': data['description'] ??
                                  data['desc'] ??
                                  'No description available',
                              'cuisine': data['category'] ??
                                  data['cuisine'] ??
                                  'General',
                              'cook': data['cook'] ??
                                  'Home Chef', // Default if missing
                              'cookId': data['cookId'] ?? '', // Capture Cook ID
                              'rating': data['rating'] ?? 4.5,
                              'ingredients':
                                  data['ingredients'] ?? ['Fresh Ingredients'],
                            });
                          }

                          // 4. Apply Filters (Search & Cuisine)
                          final filteredDishes = allDishes.where((dish) {
                            final matchesCuisine = selectedCuisine == 'All' ||
                                dish['cuisine'] == selectedCuisine;
                            final matchesSearch = dish['name']
                                .toString()
                                .toLowerCase()
                                .contains(searchQuery.toLowerCase());
                            return matchesCuisine && matchesSearch;
                          }).toList();

                          if (filteredDishes.isEmpty) {
                            return const Center(child: Text("No dishes found"));
                          }

                          // 5. Group by Cook
                          final Map<String, List<Map<String, dynamic>>>
                              dishesByCook = {};
                          for (var dish in filteredDishes) {
                            final cookName = dish['cook'] as String;
                            if (!dishesByCook.containsKey(cookName)) {
                              dishesByCook[cookName] = [];
                            }
                            dishesByCook[cookName]!.add(dish);
                          }

                          // 6. Render List of Sections
                          return ListView.builder(
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: dishesByCook.length,
                            itemBuilder: (context, index) {
                              final cookName =
                                  dishesByCook.keys.elementAt(index);
                              final cookDishes = dishesByCook[cookName]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12.0, horizontal: 4.0),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.store,
                                            color: Color(0xFF4B2E05), size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          cookName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF4B2E05),
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '${cookDishes.length} items',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.brown[400],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      childAspectRatio: 0.8,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                    ),
                                    itemCount: cookDishes.length,
                                    itemBuilder: (context, dishIndex) {
                                      final dish = cookDishes[dishIndex];
                                      final isFav = favoriteDishesList.any(
                                          (fav) => fav['id'] == dish['id']);

                                      return GestureDetector(
                                        onTap: () => showModalBottomSheet(
                                            context: context,
                                            isScrollControlled: true,
                                            backgroundColor: Colors.transparent,
                                            builder: (context) {
                                              return _dishDetails(dish);
                                            }),
                                        child: Card(
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                          ),
                                          elevation: 3,
                                          color: Colors.white,
                                          child: Stack(
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  ClipRRect(
                                                    borderRadius:
                                                        const BorderRadius
                                                            .vertical(
                                                            top:
                                                                Radius.circular(
                                                                    15)),
                                                    child: SizedBox(
                                                      width: double.infinity,
                                                      height: 100,
                                                      child: _buildImage(
                                                          dish['image']),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          dish['name'],
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  coffeeBrown),
                                                        ),
                                                        Text(
                                                          '${dish['cuisine']}',
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .brown[400],
                                                              fontSize: 12),
                                                        ),
                                                        const SizedBox(
                                                            height: 5),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Text(
                                                              '₹${dish['price']}',
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                            IconButton(
                                                              icon: const Icon(Icons
                                                                  .add_circle_outline),
                                                              color:
                                                                  coffeeBrown,
                                                              onPressed: () =>
                                                                  addToCart(
                                                                      dish),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Positioned(
                                                top: 8,
                                                right: 8,
                                                child: CircleAvatar(
                                                  backgroundColor: Colors.white
                                                      .withOpacity(0.8),
                                                  child: IconButton(
                                                    icon: Icon(
                                                      isFav
                                                          ? Icons.favorite
                                                          : Icons
                                                              .favorite_border,
                                                      color: isFav
                                                          ? Colors.red
                                                          : coffeeBrown,
                                                    ),
                                                    onPressed: () =>
                                                        toggleFavorite(dish),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  const Divider(color: Colors.brown),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dishDetails(Map<String, dynamic> dish) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
                width: double.infinity,
                height: 180,
                child: _buildImage(dish['image'])),
          ),
          const SizedBox(height: 10),
          Text(
            dish['name'],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text('${dish['cuisine']} • ${dish['cook']}'),
          const SizedBox(height: 10),
          Text(dish['desc']),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () {
              addToCart(dish);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: coffeeBrown),
            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
            label: const Text("Add to Cart",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
