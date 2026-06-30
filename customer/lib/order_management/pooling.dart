import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../home_and_browse/homepage.dart';
import '../user_profile/profile.dart';
import '../home_and_browse/stories.dart';
import '../support_and_info/support.dart';
import '../support_and_info/about.dart';
import '../home_and_browse/menu.dart';
import '../user_profile/favorites.dart';
import '../user_profile/manage_payment.dart';
import '../support_and_info/alerts.dart';
import '../home_and_browse/review.dart';
import '../support_and_info/chat.dart';
import 'pool_details.dart';

class PoolingPage extends StatefulWidget {
  const PoolingPage({super.key});

  @override
  State<PoolingPage> createState() => _PoolingPageState();
}

class _PoolingPageState extends State<PoolingPage> {
  final Color mocha = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E8C7);
  final User? currentUser = FirebaseAuth.instance.currentUser;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Refresh UI every minute to update countdowns
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Helper to handle images
  Widget _buildPoolImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Image.asset('assets/images/cook1.jpeg',
          height: 80, width: 80, fit: BoxFit.cover);
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        height: 80,
        width: 80,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
            color: Colors.grey[300],
            height: 80,
            width: 80,
            child: const Icon(Icons.group)),
      );
    }
    return Image.asset(
      imagePath,
      height: 80,
      width: 80,
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => Container(
          color: Colors.grey[300],
          height: 80,
          width: 80,
          child: const Icon(Icons.group)),
    );
  }

  // Join Pool Logic
  Future<void> _joinPool(String poolId, int currentMembers, int maxMembers,
      Map<String, dynamic> poolData) async {
    if (currentUser == null) return;
    if (currentMembers >= maxMembers) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Pool is full!")));
      return;
    }

    final quantityController = TextEditingController(text: "1");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Join Pool"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("How many items do you want to order?"),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantity"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final qty = int.tryParse(quantityController.text) ?? 1;
              Navigator.pop(context);

              try {
                await FirebaseFirestore.instance
                    .collection('pools')
                    .doc(poolId)
                    .update({
                  'memberIds': FieldValue.arrayUnion([currentUser!.uid]),
                  'currentMembers': FieldValue.increment(1),
                  'orders': FieldValue.arrayUnion([
                    {
                      'userId': currentUser!.uid,
                      'userName': currentUser!.displayName ?? 'User',
                      'quantity': qty,
                      'joinedAt': Timestamp.now(),
                    }
                  ])
                });
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Joined pool successfully!")));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error joining: \$e")));
              }
            },
            child: const Text("Join"),
          ),
        ],
      ),
    );
  }

  // Check for expired pools and create orders
  Future<void> _checkExpiration(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    final expiresAt = (data['expiresAt'] as Timestamp?)?.toDate();
    final status = data['status'] ?? 'active';

    if (status == 'active' &&
        expiresAt != null &&
        DateTime.now().isAfter(expiresAt)) {
      // Pool Expired! Create Order.
      try {
        // Prevent multiple triggers
        await FirebaseFirestore.instance
            .collection('pools')
            .doc(doc.id)
            .update({'status': 'completed'});

        final orders = List<Map<String, dynamic>>.from(data['orders'] ?? []);
        int totalQty = 0;
        for (var o in orders) {
          totalQty += (o['quantity'] as int? ?? 1);
        }

        // Create a single consolidated order for the cook
        await FirebaseFirestore.instance.collection('orders').add({
          'cookId': data['cookId'],
          'customerName': 'Pool Order (${data['currentMembers']} members)',
          'customerId': 'POOL_${doc.id}', // Special ID for pools
          'items': [
            {
              'name': data['dish'],
              'quantity': totalQty,
              'price': 0, // Price would be calculated in real app
              'customizations': 'Pooled Order',
            }
          ],
          'totalPrice': 0, // Placeholder
          'status': 'pending',
          'orderTime': FieldValue.serverTimestamp(),
          'specialInstructions': 'Pooled Order from ${data['location']}',
          'isPoolOrder': true,
          'poolId': doc.id,
        });

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Pool finished! Order sent to cook.")));
      } catch (e) {
        print("Error closing pool: \$e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text(
          "Home Bites",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          Image.asset(
            'assets/bg/bg1.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(color: beige.withOpacity(0.4)),

          // Live Data Stream
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('pools')
                .where('status', isEqualTo: 'active')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text("Error loading pools"));
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data?.docs ?? [];

              // Filter pools locally
              final myPools = <DocumentSnapshot>[];
              final availablePools = <DocumentSnapshot>[];

              for (var doc in docs) {
                _checkExpiration(doc); // Check if expired

                final data = doc.data() as Map<String, dynamic>;
                final members = List<String>.from(data['memberIds'] ?? []);

                if (currentUser != null && members.contains(currentUser!.uid)) {
                  myPools.add(doc);
                } else {
                  availablePools.add(doc);
                }
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        "Join a Pool",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: mocha,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "People near you are ordering together. "
                      "Join a group to share delivery costs! Pools close in 4 hours.",
                      style: TextStyle(fontSize: 16, color: mocha),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 25),

                    // Available pools section
                    if (availablePools.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Center(
                            child: Text("No new pools available nearby.")),
                      )
                    else
                      Column(
                        children: availablePools.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return _buildPoolingCard(doc.id, data, false);
                        }).toList(),
                      ),

                    const SizedBox(height: 35),

                    // My Pools section
                    Text(
                      "My Pools",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: mocha,
                      ),
                    ),
                    const SizedBox(height: 15),
                    if (myPools.isEmpty)
                      Center(
                        child: Text(
                          "You haven’t joined any pools yet!",
                          style: TextStyle(color: mocha, fontSize: 16),
                        ),
                      )
                    else
                      Column(
                        children: myPools.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return _buildPoolingCard(doc.id, data, true);
                        }).toList(),
                      ),

                    const SizedBox(height: 30),
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mocha,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 28),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.group_add, color: Colors.white),
                        label: const Text(
                          "Create New Pool",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18),
                        ),
                        onPressed: _showCreatePoolDialog,
                      ),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- Pool card ---
  Widget _buildPoolingCard(
      String docId, Map<String, dynamic> data, bool isMyPool) {
    final cookName = data['cook'] ?? 'Unknown Cook';
    final dishName = data['dish'] ?? 'Dish';
    final location = data['location'] ?? 'Unknown';
    final current = data['currentMembers'] ?? 0;
    final max = data['maxMembers'] ?? 5;
    // Use dish image if available, else cook image, else placeholder
    final image =
        data['dishImage'] ?? data['image'] ?? 'assets/images/cook1.jpeg';
    final expiresAt = (data['expiresAt'] as Timestamp?)?.toDate();

    String timeLeft = "Active";
    if (expiresAt != null) {
      final diff = expiresAt.difference(DateTime.now());
      if (diff.isNegative) {
        timeLeft = "Closing...";
      } else {
        timeLeft = "${diff.inHours}h ${diff.inMinutes.remainder(60)}m left";
      }
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                PoolDetailsPage(poolId: docId, poolData: data),
          ),
        );
      },
      child: Card(
        color: Colors.white.withOpacity(0.9),
        margin: const EdgeInsets.symmetric(vertical: 10),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _buildPoolImage(image),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cookName,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: mocha)),
                    Text(dishName,
                        style: TextStyle(fontSize: 16, color: mocha)),
                    Text("📍 $location",
                        style: const TextStyle(color: Colors.brown)),
                    Text("👥 Members: $current/$max",
                        style: const TextStyle(color: Colors.brown)),
                    Text("⏳ $timeLeft",
                        style: const TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              if (isMyPool)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mocha,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    // Open Chat
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ChatPage()));
                  },
                  child: const Text(
                    "Chat",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                )
              else
                const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // --- Drawer ---
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: beige,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: mocha),
            child: const Text("Home Bites",
                style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          _drawerItem(Icons.person, "Profile", const ProfilePage(), context),
          _drawerItem(
              Icons.book, "Cook Stories", const CookStoriesPage(), context),
          _drawerItem(
              Icons.reviews, "Reviews", const RatingReviewPage(), context),
          _drawerItem(
              Icons.support_agent, "Support", const SupportFaqPage(), context),
          _drawerItem(
              Icons.info_outline, "About", const LegalAboutPage(), context),
          _drawerItem(Icons.menu_book, "Menu", const MenuPage(), context),
          _drawerItem(
              Icons.favorite, "Favorites", const FavoritesPage(), context),
          _drawerItem(Icons.group, "Pooling", const PoolingPage(), context),
          _drawerItem(
              Icons.payment, "Manage Payment", ManagePaymentsPage(), context),
          _drawerItem(
              Icons.notifications, "Alerts", NotificationsPage(), context),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  static ListTile _drawerItem(
      IconData icon, String title, Widget page, BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4B2E05)),
      title: Text(title, style: const TextStyle(color: Color(0xFF4B2E05))),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
    );
  }

  // --- Create Pool Dialog ---
  void _showCreatePoolDialog() {
    final locationController = TextEditingController();
    final membersController = TextEditingController(text: "5");
    String? selectedCookId;
    String? selectedCookName;
    String? selectedDishName;
    String? selectedDishImage; // Store selected dish image
    double? selectedDishPrice;
    String? selectedDishDescription;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: beige,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text("Create New Pool",
                style: TextStyle(color: mocha, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  // Fetch Cooks Dropdown
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('cooks')
                        .where('isOnline', isEqualTo: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }
                      final cooks = snapshot.data!.docs;
                      return DropdownButtonFormField<String>(
                        initialValue: selectedCookId,
                        hint: const Text("Select Cook"),
                        items: cooks.map<DropdownMenuItem<String>>((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          // Use businessName or displayName
                          final name = data['businessName'] ??
                              data['displayName'] ??
                              'Unknown Cook';
                          return DropdownMenuItem(
                            value: doc.id,
                            child: Text(name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedCookId = val;
                            selectedDishName =
                                null; // Reset dish when cook changes
                            selectedDishImage = null;
                            selectedDishPrice = null;
                            selectedDishDescription = null;
                            // Update name
                            final doc = cooks.firstWhere((d) => d.id == val);
                            final data = doc.data() as Map<String, dynamic>;
                            selectedCookName = data['businessName'] ??
                                data['displayName'] ??
                                'Unknown Cook';
                          });
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // Fetch Dishes Dropdown (Dependent on Cook)
                  if (selectedCookId != null)
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('cooks')
                          .doc(selectedCookId)
                          .collection('menu')
                          .where('isAvailable', isEqualTo: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Text(
                              "No available dishes for this cook.");
                        }

                        final dishes = snapshot.data!.docs;
                        return DropdownButtonFormField<String>(
                          initialValue: selectedDishName,
                          hint: const Text("Select Dish"),
                          items: dishes.map<DropdownMenuItem<String>>((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final name = data['name'] ?? 'Unknown Dish';
                            return DropdownMenuItem(
                              value: name,
                              child: Text(name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedDishName = val;
                              // Find image safely
                              final doc = dishes
                                  .firstWhere((d) => d.get('name') == val);
                              final dData = doc.data() as Map<String, dynamic>;
                              selectedDishImage = dData['imageUrl'];
                              selectedDishPrice =
                                  (dData['price'] as num?)?.toDouble();
                              selectedDishDescription = dData['description'];
                              print(
                                  "Selected Dish: $val, Price: $selectedDishPrice"); // Debug log
                            });
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                    )
                  else
                    const Text("Select a cook to see dishes",
                        style: TextStyle(color: Colors.grey)),

                  const SizedBox(height: 10),
                  _inputField("Location", locationController),
                  _inputField("Member Limit (e.g. 5)", membersController),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel", style: TextStyle(color: mocha)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: mocha),
                onPressed: () async {
                  if (selectedCookId != null &&
                      selectedDishName != null &&
                      locationController.text.isNotEmpty &&
                      currentUser != null) {
                    try {
                      // Create Pool in Firestore
                      await FirebaseFirestore.instance.collection('pools').add({
                        'cook': selectedCookName,
                        'cookId': selectedCookId,
                        'dish': selectedDishName,
                        'dishImage': selectedDishImage, // Save image URL
                        'price': selectedDishPrice, // Save price
                        'description':
                            selectedDishDescription, // Save description
                        'location': locationController.text,
                        'currentMembers': 1,
                        'maxMembers': int.tryParse(membersController.text) ?? 5,
                        'memberIds': [currentUser!.uid],
                        'orders': [
                          {
                            'userId': currentUser!.uid,
                            'userName': currentUser!.displayName ?? 'Creator',
                            'quantity': 1,
                            'joinedAt': Timestamp.now(),
                          }
                        ],
                        'creatorId': currentUser!.uid,
                        'image': 'assets/images/cook2.jpeg', // Fallback
                        'createdAt': FieldValue.serverTimestamp(),
                        'expiresAt': Timestamp.fromDate(
                            DateTime.now().add(const Duration(hours: 4))),
                        'status': 'active',
                      });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Your new pool has been created!")));
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Failed to create pool: $e")));
                    }
                  }
                },
                child:
                    const Text("Create", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: mocha),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
