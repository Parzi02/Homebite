import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import '../services/database_service.dart';
import '../services/cart_service.dart';
import 'order_success.dart';

class PaymentPage extends StatefulWidget {
  final double totalPrice;
  final String address; // Required for backend
  final List<OrderItem> cartItems; // Required for backend

  const PaymentPage({
    super.key,
    required this.totalPrice,
    required this.address,
    required this.cartItems,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage>
    with SingleTickerProviderStateMixin {
  final Color coffeeBrown = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E9DA);

  late AnimationController _controller;

  // State for UI selection
  String _selectedMethod = 'card';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    // 1. Check if user is logged in
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please log in to order")));
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // 2. Play Animation
      await _controller.forward();

      // 3. Send Order to Firebase (The Cook will see this!)
      await DatabaseService().placeOrder(
        userId: user.uid,
        userName: user.displayName ?? "Hungry Customer",
        items: widget.cartItems,
        total: widget.totalPrice,
      );

      // 4. Clear the Cart
      CartService.instance.clearCart();

      // 5. Navigate to Success Screen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OrderSuccessPage()),
        );
      }
    } catch (e) {
      // Handle Errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Payment Failed: $e")),
        );
        _controller.reverse(); // Reset animation on failure
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: const Text('Payment',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Payment Method Selection Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Select Payment Method',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    RadioListTile<String>(
                      value: 'card',
                      groupValue: _selectedMethod,
                      activeColor: coffeeBrown,
                      onChanged: (val) =>
                          setState(() => _selectedMethod = val!),
                      title: const Text('Credit / Debit Card'),
                    ),
                    RadioListTile<String>(
                      value: 'upi',
                      groupValue: _selectedMethod,
                      activeColor: coffeeBrown,
                      onChanged: (val) =>
                          setState(() => _selectedMethod = val!),
                      title: const Text('UPI / Google Pay / PhonePe'),
                    ),
                    RadioListTile<String>(
                      value: 'cod',
                      groupValue: _selectedMethod,
                      activeColor: coffeeBrown,
                      onChanged: (val) =>
                          setState(() => _selectedMethod = val!),
                      title: const Text('Cash on Delivery'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Address Summary (Optional visual confirmation)
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Delivering to: ${widget.address}",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Pay Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: coffeeBrown,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _isProcessing ? null : _processPayment,
              child: _isProcessing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text(
                      'Pay Now',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              'Total: ₹${widget.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
