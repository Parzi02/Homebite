import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/chat_service.dart';

class PoolDetailsPage extends StatefulWidget {
  final String poolId;
  final Map<String, dynamic> poolData;

  const PoolDetailsPage(
      {super.key, required this.poolId, required this.poolData});

  @override
  State<PoolDetailsPage> createState() => _PoolDetailsPageState();
}

class _PoolDetailsPageState extends State<PoolDetailsPage> {
  final Color mocha = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E8C7);
  final User? currentUser = FirebaseAuth.instance.currentUser;
  int _quantity = 1;

  // Helper to handle images
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Image.asset('assets/images/cook1.jpeg',
          height: 200, width: double.infinity, fit: BoxFit.cover);
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
            color: Colors.grey[300],
            height: 200,
            child: const Icon(Icons.restaurant, size: 50)),
      );
    }
    return Image.asset(
      imagePath,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => Container(
          color: Colors.grey[300],
          height: 200,
          child: const Icon(Icons.restaurant, size: 50)),
    );
  }

  void _showPaymentDialog(double totalPrice) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Payment Required"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Total Amount: ₹${totalPrice.toStringAsFixed(2)}"),
            const SizedBox(height: 20),
            const Text("Select Payment Method:"),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.credit_card, color: Colors.blue),
              title: const Text("Credit/Debit Card"),
              onTap: () {
                Navigator.pop(context);
                _processPaymentAndJoin();
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code, color: Colors.green),
              title: const Text("UPI / Wallet"),
              onTap: () {
                Navigator.pop(context);
                _processPaymentAndJoin();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPaymentAndJoin() async {
    // Simulate payment processing
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    await Future.delayed(const Duration(seconds: 2)); // Mock delay

    if (mounted) Navigator.pop(context); // Close loading

    // Join Pool Logic
    try {
      await FirebaseFirestore.instance
          .collection('pools')
          .doc(widget.poolId)
          .update({
        'memberIds': FieldValue.arrayUnion([currentUser!.uid]),
        'currentMembers': FieldValue.increment(1),
        'orders': FieldValue.arrayUnion([
          {
            'userId': currentUser!.uid,
            'userName': currentUser!.displayName ?? 'User',
            'quantity': _quantity,
            'joinedAt': Timestamp.now(),
            'paidAmount': (widget.poolData['price'] ?? 0) * _quantity,
            'paymentStatus': 'paid',
          }
        ])
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Payment Successful! You joined the pool.")));
        Navigator.pop(context); // Go back to pooling page
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error joining: $e")));
      }
    }
  }

  String? _description;
  double? _price;
  String? _image;

  @override
  void initState() {
    super.initState();
    _loadMissingDetails();
  }

  Future<void> _loadMissingDetails() async {
    final data = widget.poolData;
    if (data['price'] != null &&
        data['description'] != null &&
        data['dishImage'] != null) {
      return; // All data present
    }

    final cookId = data['cookId'];
    final dishName = data['dish'];

    if (cookId != null && dishName != null) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection('cooks')
            .doc(cookId)
            .collection('menu')
            .where('name', isEqualTo: dishName)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          final menuData = snapshot.docs.first.data();
          if (mounted) {
            setState(() {
              if (data['price'] == null) {
                _price = (menuData['price'] as num?)?.toDouble();
              }
              if (data['description'] == null) {
                _description = menuData['description'];
              }
              if (data['dishImage'] == null) {
                _image = menuData['imageUrl'];
              }
            });
          }
        }
      } catch (e) {
        print("Error fetching details: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.poolData;
    final cookName = data['cook'] ?? 'Unknown Cook';
    final dishName = data['dish'] ?? 'Dish';

    // Use fetched data if available, else fallback to pool data
    final description =
        _description ?? data['description'] ?? 'No description available.';
    final price = _price ?? (data['price'] as num?)?.toDouble() ?? 0.0;
    final image = _image ??
        data['dishImage'] ??
        data['image'] ??
        'assets/images/cook1.jpeg';

    final location = data['location'] ?? 'Unknown';
    final current = data['currentMembers'] ?? 0;
    final max = data['maxMembers'] ?? 5;
    final memberIds = List<String>.from(data['memberIds'] ?? []);
    final isMember =
        currentUser != null && memberIds.contains(currentUser!.uid);
    final isFull = current >= max;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title:
            const Text("Pool Details", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(image),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          dishName,
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: mocha),
                        ),
                      ),
                      Text(
                        "₹${price.toStringAsFixed(2)}",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text("by $cookName",
                          style:
                              TextStyle(fontSize: 18, color: Colors.grey[700])),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.chat, color: Colors.brown),
                        onPressed: () {
                          if (data['cookId'] != null) {
                            startChat(context, data['cookId'], cookName);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(description, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 8),
                      Text("Location: $location",
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.group, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text("Members: $current / $max",
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text("Current Members:",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  // List members (using dummy avatars for now as we only have IDs/Names in orders)
                  // We can fetch names from orders array in poolData
                  ...((data['orders'] as List<dynamic>? ?? []).map((o) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: mocha,
                        child: Text(
                            (o['userName'] != null && o['userName'].isNotEmpty)
                                ? o['userName'][0].toUpperCase()
                                : 'U',
                            style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(o['userName'] ?? 'User'),
                      subtitle: Text("Qty: ${o['quantity']}"),
                    );
                  }).toList()),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: !isMember && !isFull
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Quantity:",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButton<int>(
                          value: _quantity,
                          items: [1, 2, 3, 4, 5]
                              .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e.toString()),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _quantity = val!;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mocha,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 12),
                    ),
                    onPressed: () {
                      final total = price * _quantity;
                      _showPaymentDialog(total);
                    },
                    child: Text(
                      "Join & Pay ₹${(price * _quantity).toStringAsFixed(2)}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
          : isMember
              ? Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.green[100],
                  child: const Text(
                    "You have joined this pool!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[300],
                  child: const Text(
                    "Pool is Full",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
    );
  }
}
