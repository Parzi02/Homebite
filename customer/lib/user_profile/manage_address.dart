import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth

class ManageAddressesPage extends StatefulWidget {
  const ManageAddressesPage({super.key});

  @override
  State<ManageAddressesPage> createState() => _ManageAddressesPageState();
}

class _ManageAddressesPageState extends State<ManageAddressesPage> {
  final Color coffeeBrown = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E9DA);
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // --- CRUD Operations ---

  // 1. Add or Update Address
  Future<void> _saveAddress(
      {String? docId,
      required String label,
      required String address,
      bool isDefault = false}) async {
    if (currentUser == null) return;

    final data = {
      'userId': currentUser!.uid,
      'label': label, // e.g., Home, Work
      'address': address,
      'isDefault': isDefault,
      'timestamp': FieldValue.serverTimestamp(),
    };

    try {
      if (docId == null) {
        // Add New
        await FirebaseFirestore.instance.collection('addresses').add(data);
      } else {
        // Update Existing
        await FirebaseFirestore.instance
            .collection('addresses')
            .doc(docId)
            .update(data);
      }
      if (mounted) Navigator.pop(context); // Close dialog
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // 2. Delete Address
  Future<void> _deleteAddress(String docId) async {
    await FirebaseFirestore.instance
        .collection('addresses')
        .doc(docId)
        .delete();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Address removed")));
    }
  }

  // --- UI Dialog for Adding/Editing ---
  void _showAddressDialog(
      {String? docId,
      String? currentLabel,
      String? currentAddress,
      bool currentDefault = false}) {
    final labelController = TextEditingController(text: currentLabel);
    final addressController = TextEditingController(text: currentAddress);
    bool isDefault = currentDefault;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: beige,
          title: Text(docId == null ? "Add Address" : "Edit Address",
              style:
                  TextStyle(color: coffeeBrown, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: InputDecoration(
                  labelText: "Label (e.g. Home, Work)",
                  labelStyle: TextStyle(color: coffeeBrown),
                  focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: coffeeBrown)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: "Full Address",
                  labelStyle: TextStyle(color: coffeeBrown),
                  focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: coffeeBrown)),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                title: const Text("Set as Default"),
                value: isDefault,
                activeColor: coffeeBrown,
                onChanged: (val) => setState(() => isDefault = val!),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: coffeeBrown)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: coffeeBrown),
              onPressed: () {
                if (labelController.text.isNotEmpty &&
                    addressController.text.isNotEmpty) {
                  _saveAddress(
                      docId: docId,
                      label: labelController.text.trim(),
                      address: addressController.text.trim(),
                      isDefault: isDefault);
                }
              },
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        title: const Text('Manage Addresses',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: coffeeBrown,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: currentUser == null
          ? const Center(child: Text("Please log in to manage addresses"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('addresses')
                  .where('userId', isEqualTo: currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                // Sort client-side to avoid index issues
                docs.sort((a, b) {
                  final t1 = a['timestamp'] as Timestamp?;
                  final t2 = b['timestamp'] as Timestamp?;
                  if (t1 == null || t2 == null) return 0;
                  return t2.compareTo(t1); // Descending
                });

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // List of Addresses
                    ...docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final isDefault = data['isDefault'] ?? false;

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: Icon(
                            data['label'].toString().toLowerCase() == 'work'
                                ? Icons.work
                                : Icons.home,
                            color: coffeeBrown,
                          ),
                          title: Text(
                            data['label'],
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: coffeeBrown),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['address']),
                              if (isDefault)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    "Default Delivery Location",
                                    style: TextStyle(
                                        color: Colors.green[700],
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blueGrey),
                                onPressed: () => _showAddressDialog(
                                  docId: doc.id,
                                  currentLabel: data['label'],
                                  currentAddress: data['address'],
                                  currentDefault: isDefault,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent),
                                onPressed: () => _deleteAddress(doc.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const Divider(),

                    // Add New Button
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: coffeeBrown.withOpacity(0.1),
                            shape: BoxShape.circle),
                        child: Icon(Icons.add_location_alt, color: coffeeBrown),
                      ),
                      title: Text("Add New Address",
                          style: TextStyle(
                              color: coffeeBrown, fontWeight: FontWeight.bold)),
                      onTap: () => _showAddressDialog(),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
