import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'review.dart';
import '../support_and_info/chat.dart';
import 'menu.dart';
import 'cook_details.dart'; // Import CookDetailsPage
import '../order_management/order_history.dart';
import '../support_and_info/alerts.dart';

import '../cart_and_checkout/cart.dart';
import '../services/cart_service.dart';
import '../services/navigation_service.dart';
import '../widgets/shared_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Pages for each tab
  final List<Widget> _pages = [
    const _HomeView(),
    const MenuPage(),
    const CartPage(),
    const OrderHistoryPage(),
    const NotificationsPage(),
  ];

  Widget _buildBadgedIcon(IconData icon, {bool hasUnreadAlerts = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (hasUnreadAlerts)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color mocha = const Color(0xFF6B4F4F);
    final Color beige = const Color(0xFFF5E8C7);

    return ValueListenableBuilder<int>(
      valueListenable: NavigationService.instance.selectedIndexNotifier,
      builder: (context, currentIndex, child) {
        return Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: NavigationBarTheme(
            data: NavigationBarThemeData(
              indicatorColor: mocha.withOpacity(0.2),
              labelTextStyle: WidgetStateProperty.all(
                TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: mocha),
              ),
            ),
            child: NavigationBar(
              height: 70,
              backgroundColor: beige,
              selectedIndex: currentIndex,
              onDestinationSelected: (index) {
                NavigationService.instance.setIndex(index);
              },
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  label: 'Menu',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.shopping_cart_outlined),
                  selectedIcon: Icon(Icons.shopping_cart),
                  label: 'Cart',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Orders',
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('notifications')
                      .where('userId',
                          isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final hasAlerts =
                        snapshot.hasData && snapshot.data!.docs.isNotEmpty;
                    return NavigationDestination(
                      icon: _buildBadgedIcon(Icons.notifications_outlined,
                          hasUnreadAlerts: hasAlerts),
                      selectedIcon: _buildBadgedIcon(Icons.notifications,
                          hasUnreadAlerts: hasAlerts),
                      label: 'Alerts',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  // Helper to handle Network vs Asset images
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Image.asset('assets/images/dish1.jpeg',
          width: 120, height: 120, fit: BoxFit.cover);
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
            color: Colors.grey[300],
            width: 120,
            height: 120,
            child: const Icon(Icons.broken_image)),
      );
    }
    return Image.asset(imagePath, width: 120, height: 120, fit: BoxFit.cover);
  }

  ImageProvider _buildImageProvider(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return const AssetImage('assets/images/cook1.jpeg');
    }
    if (imagePath.startsWith('http')) {
      return NetworkImage(imagePath);
    }
    return AssetImage('assets/images/$imagePath');
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFF6B4F4F),
          fontFamily: 'Serif',
        ),
      ),
    );
  }

  Widget _dishDetails(BuildContext context, Map<String, dynamic> dish) {
    final Color coffeeBrown = const Color(0xFF4B2E05);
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
                child: _buildImage(dish['image'] ?? dish['imageUrl'])),
          ),
          const SizedBox(height: 10),
          Text(
            dish['name'] ?? 'Unknown Dish',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
              '${dish['category'] ?? dish['cuisine'] ?? 'General'} • ${dish['cook'] ?? 'Home Chef'}'),
          const SizedBox(height: 10),
          Text(dish['description'] ??
              dish['desc'] ??
              'No description available.'),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () {
              // Use CartService to add item
              CartService.instance.addToCart(dish);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${dish['name']} added to cart!'),
                  backgroundColor: coffeeBrown,
                  duration: const Duration(seconds: 1),
                ),
              );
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

  @override
  Widget build(BuildContext context) {
    final Color mocha = const Color(0xFF6B4F4F);
    final Color beige = const Color(0xFFF5E8C7);

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text(
          "Home Bites",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const RatingReviewPage()),
              );
            },
            child: const Text("Review", style: TextStyle(color: Colors.white)),
          ),
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: () {
              NavigationService.instance.setIndex(0);
            },
          ),
        ],
      ),
      drawer: const SharedDrawer(), // Use SharedDrawer
      body: Stack(
        fit: StackFit.expand, // Ensure background fills screen
        children: [
          // FIX: Using Positioned.fill ensures the image covers the ENTIRE area
          Positioned.fill(
            child: Image.asset(
              'assets/bg/bg1.jpeg',
              fit: BoxFit.cover, // Ensures no gaps
              errorBuilder: (c, o, s) => Container(color: beige),
            ),
          ),

          // FIX: Using Positioned.fill for the overlay as well
          Positioned.fill(
            // Reverted to use withValues as requested
            child: Container(
                color: const Color(0xFFF5E8C7).withValues(alpha: 0.4)),
          ),

          // Main content
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _sectionTitle('Popular Dishes Today'),

                // Live Data: Fetch from Firebase
                SizedBox(
                  height: 165,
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
                            .limit(20)
                            .snapshots(),
                        builder: (context, menuSnapshot) {
                          if (!menuSnapshot.hasData) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          // 3. Filter by Online Cooks AND Availability
                          final allDocs = menuSnapshot.data!.docs;
                          final docs = allDocs
                              .where((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                final cookId = data['cookId'];
                                final isAvailable = data['isAvailable'] == true;
                                // Check if cook is online
                                final isCookOnline =
                                    onlineCookIds.contains(cookId);

                                return isAvailable && isCookOnline;
                              })
                              .take(5)
                              .toList();

                          if (docs.isEmpty) {
                            return const Center(
                              child: Text(
                                "No dishes available right now.",
                                style: TextStyle(
                                    fontSize: 14, color: Colors.black54),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }

                          return ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final data =
                                  docs[index].data() as Map<String, dynamic>;
                              return GestureDetector(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        _dishDetails(context, data),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 12.0),
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: _buildImage(
                                            data['image'] ?? data['imageUrl']),
                                      ),
                                      const SizedBox(height: 4),
                                      SizedBox(
                                        width: 120,
                                        child: Text(
                                          data['name'] ?? 'Unknown',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12),
                                          textAlign: TextAlign.left,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),
                _sectionTitle('Top Cooks'),
                SizedBox(
                  height: 185, // Increased height to prevent overflow
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('cooks')
                        .orderBy('rating', descending: true)
                        .limit(5)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = snapshot.data!.docs;
                      if (docs.isEmpty) {
                        return const Center(child: Text("No cooks found"));
                      }
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data =
                              docs[index].data() as Map<String, dynamic>;
                          final cookId = docs[index].id;
                          // Ensure ID is passed
                          final cookData = {
                            ...data,
                            'id': cookId,
                            'image':
                                data['imageUrl'] ?? 'assets/images/cook1.jpeg',
                            'name': data['displayName'] ??
                                data['businessName'] ??
                                data['cookName'] ??
                                data['name'] ??
                                'Chef',
                            'location': data['address'] ?? 'Home Kitchen',
                          }; // Normalize data

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CookDetailsPage(
                                    cookData: cookData.map(
                                        (k, v) => MapEntry(k, v.toString())),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: 120, // Increased width
                              margin: const EdgeInsets.only(right: 16),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 110, // Increased size
                                      height: 110, // Increased size
                                      child: Image(
                                        image: _buildImageProvider(
                                            cookData['image']),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cookData['name'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14), // Increased font size
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),
                _sectionTitle('Favourite Dishes'),
                _imageRow(['fav1.jpeg', 'fav2.jpeg', 'fav3.jpeg']),

                const SizedBox(height: 100),
              ],
            ),
          ),

          // Floating buttons
          Positioned(
            bottom: 25,
            left: 20,
            child: SizedBox(
              width: 60,
              height: 60,
              child: FloatingActionButton(
                heroTag: 'pool',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChatPage()),
                  );
                },
                child: const Icon(Icons.chat_bubble,
                    color: Colors.white, size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Removed _dishDetails from here

  // Removed _sectionTitle from here

  Widget _imageRow(List<String> imageNames) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: imageNames.map((img) {
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/$img',
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) => Container(
                    width: 120,
                    height: 120,
                    // Reverted to use withValues
                    color: Colors.white.withValues(alpha: 0.5),
                    child: const Icon(Icons.image, color: Colors.grey)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
