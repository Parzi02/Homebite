import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import 'payment.dart';

class CheckoutPage extends StatefulWidget {
  final double totalPrice;
  final List<OrderItem> cartItems;

  const CheckoutPage({
    super.key,
    required this.totalPrice,
    required this.cartItems,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final Color coffeeBrown = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E9DA);
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Selection State
  String? _selectedAddressId;
  String _selectedAddressText = '';
  bool _isCustomAddress = false;

  final TextEditingController _customAddressController = TextEditingController();

  @override
  void dispose() {
    _customAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: const Text('Checkout',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select Delivery Address",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // Expanded List of Addresses
            Expanded(
              child: currentUser == null
                  ? const Center(child: Text("Please log in"))
                  : StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('addresses')
                          .where('userId', isEqualTo: currentUser!.uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(child: Text("Error: ${snapshot.error}"));
                        }
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        final docs = snapshot.data?.docs ?? [];
                        // Sort client-side
                        docs.sort((a, b) {
                          final t1 = a['timestamp'] as Timestamp?;
                          final t2 = b['timestamp'] as Timestamp?;
                          if (t1 == null || t2 == null) return 0;
                          return t2.compareTo(t1);
                        });

                        return ListView(
                          children: [
                            // Saved Addresses
                            ...docs.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final address = data['address'] as String;
                              final label = data['label'] as String;
                              final isDefault = data['isDefault'] ?? false;

                              // Auto-select default if nothing selected yet
                              if (_selectedAddressId == null && !_isCustomAddress && isDefault) {
                                // Defer state update to avoid build error
                                Future.microtask(() {
                                  if (mounted && _selectedAddressId == null) {
                                    setState(() {
                                      _selectedAddressId = doc.id;
                                      _selectedAddressText = address;
                                    });
                                  }
                                });
                              }

                              return RadioListTile<String>(
                                value: doc.id,
                                groupValue: _isCustomAddress ? null : _selectedAddressId,
                                activeColor: coffeeBrown,
                                title: Text(label,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(address),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedAddressId = val;
                                    _selectedAddressText = address;
                                    _isCustomAddress = false;
                                  });
                                },
                                secondary: Icon(
                                  label.toLowerCase() == 'work'
                                      ? Icons.work
                                      : Icons.home,
                                  color: coffeeBrown,
                                ),
                              );
                            }),

                            // "Other" Option
                            RadioListTile<String>(
                              value: 'custom',
                              groupValue: _isCustomAddress ? 'custom' : null,
                              activeColor: coffeeBrown,
                              title: const Text("Other Address",
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              onChanged: (val) {
                                setState(() {
                                  _isCustomAddress = true;
                                  _selectedAddressId = null;
                                  _selectedAddressText =
                                      _customAddressController.text;
                                });
                              },
                              secondary:
                                  Icon(Icons.location_on, color: coffeeBrown),
                            ),

                            // Custom Address Input (Visible only if "Other" selected)
                            if (_isCustomAddress)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: TextField(
                                  controller: _customAddressController,
                                  maxLines: 3,
                                  onChanged: (val) {
                                    _selectedAddressText = val;
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Enter Address',
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),

            const SizedBox(height: 10),
            
            // Total & Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount',
                          style: TextStyle(fontSize: 16)),
                      Text('₹${widget.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                              color: coffeeBrown,
                              fontWeight: FontWeight.bold,
                              fontSize: 20)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: coffeeBrown,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      final addressToUse = _isCustomAddress
                          ? _customAddressController.text.trim()
                          : _selectedAddressText;

                      if (addressToUse.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please select or enter a delivery address')),
                        );
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentPage(
                            totalPrice: widget.totalPrice,
                            address: addressToUse,
                            cartItems: widget.cartItems,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Proceed to Payment',
                      style: TextStyle(fontSize: 16, color: Colors.white),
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
