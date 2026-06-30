import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth

class ManagePaymentsPage extends StatefulWidget {
  const ManagePaymentsPage({super.key});

  @override
  _ManagePaymentsPageState createState() => _ManagePaymentsPageState();
}

class _ManagePaymentsPageState extends State<ManagePaymentsPage> {
  final Color coffeeBrown = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E9DA);
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // --- Logic to Set Default Payment Method ---
  Future<void> _setDefault(String docId) async {
    if (currentUser == null) return;

    final batch = FirebaseFirestore.instance.batch();
    final collection = FirebaseFirestore.instance.collection('payment_methods');

    // 1. Get all user's payment methods
    final snapshot =
        await collection.where('userId', isEqualTo: currentUser!.uid).get();

    // 2. Set all to false
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isDefault': false});
    }

    // 3. Set selected to true
    batch.update(collection.doc(docId), {'isDefault': true});

    await batch.commit();
  }

  // --- Logic to Delete Payment Method ---
  Future<void> _deletePaymentMethod(String docId) async {
    await FirebaseFirestore.instance
        .collection('payment_methods')
        .doc(docId)
        .delete();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment method removed")));
    }
  }

  // --- Logic to Add Dummy Payment Method (Simulation) ---
  Future<void> _addPaymentMethodDialog() async {
    final typeController = TextEditingController();
    final numberController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: beige,
        title: Text("Add Payment Method",
            style: TextStyle(color: coffeeBrown, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: typeController,
              decoration: InputDecoration(
                  labelText: "Type (e.g., Visa, UPI)",
                  labelStyle: TextStyle(color: coffeeBrown)),
            ),
            TextField(
              controller: numberController,
              decoration: InputDecoration(
                  labelText: "Number / ID (Masked)",
                  labelStyle: TextStyle(color: coffeeBrown)),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: coffeeBrown))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: coffeeBrown),
            onPressed: () async {
              if (typeController.text.isNotEmpty &&
                  numberController.text.isNotEmpty &&
                  currentUser != null) {
                await FirebaseFirestore.instance
                    .collection('payment_methods')
                    .add({
                  'userId': currentUser!.uid,
                  'type': typeController.text,
                  'number': numberController
                      .text, // In real app, never store raw numbers!
                  'isDefault': false,
                  'timestamp': FieldValue.serverTimestamp(),
                });
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text("Add", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: const Text(
          "Manage Payments",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: currentUser == null
          ? const Center(child: Text("Please log in to manage payments"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('payment_methods')
                  .where('userId', isEqualTo: currentUser!.uid)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.credit_card_off,
                            size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        Text("No payment methods saved",
                            style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final isDefault = data['isDefault'] ?? false;
                    final type = data['type'] ?? 'Card';

                    IconData icon;
                    if (type.toString().toLowerCase().contains('upi')) {
                      icon = Icons.account_balance_wallet;
                    } else {
                      icon = Icons.credit_card;
                    }

                    return Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: isDefault
                            ? const BorderSide(color: Colors.green, width: 2)
                            : BorderSide.none,
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: ListTile(
                        leading: Icon(icon, color: coffeeBrown),
                        title: Text(type,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: coffeeBrown)),
                        subtitle: Text(data['number'] ?? '****'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isDefault)
                              const Chip(
                                label: Text('Default'),
                                backgroundColor: Colors.green,
                                labelStyle: TextStyle(
                                    color: Colors.white, fontSize: 10),
                                visualDensity: VisualDensity.compact,
                              )
                            else
                              TextButton(
                                onPressed: () => _setDefault(doc.id),
                                child: Text(
                                  'Set Default',
                                  style: TextStyle(
                                      color: coffeeBrown, fontSize: 12),
                                ),
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.redAccent, size: 20),
                              onPressed: () => _deletePaymentMethod(doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: coffeeBrown,
        onPressed: _addPaymentMethodDialog,
        icon: const Icon(Icons.add_card, color: Colors.white),
        label: const Text(
          "Add Payment Method",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
