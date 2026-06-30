import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth
import 'homepage.dart';

import '../widgets/shared_drawer.dart'; // Import SharedDrawer

class RatingReviewPage extends StatefulWidget {
  const RatingReviewPage({super.key});

  @override
  State<RatingReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<RatingReviewPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCook;

  double _rating = 0.0;
  final TextEditingController _commentsController = TextEditingController();

  // Note: Ideally, Cooks should also be fetched from a 'users' collection where role='cook'
  // For now, we keep this list, but you can replace it with a StreamBuilder similar to dishes below.
  // final List<String> _cooks = ["Anita Sharma", "Ravi Menon", "Priya Das"];

  // We removed the hardcoded _dishes list to fetch from Firebase instead.

  // 3. Helper function to submit review to Firebase
  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a star rating")),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      final customerName = user?.displayName ?? 'Anonymous Customer';

      // Save to cooks/{cookId}/reviews
      await FirebaseFirestore.instance
          .collection('cooks')
          .doc(_selectedCook) // _selectedCook is now the cookId
          .collection('reviews')
          .add({
        'customerName': customerName,
        'rating': _rating.toInt(),
        'comment': _commentsController.text.trim(),
        'date': FieldValue.serverTimestamp(), // Matches Cook App 'date' field
        'userId': user?.uid ?? 'anonymous',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Feedback submitted successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      _formKey.currentState!.reset();
      _commentsController.clear();
      setState(() {
        _rating = 0;
        _selectedCook = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error submitting feedback: $e")),
      );
    }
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
      drawer: const SharedDrawer(), // Use SharedDrawer
      body: Stack(
        children: [
          Image.asset(
            'assets/bg/bg1.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(color: const Color.fromRGBO(245, 232, 199, 0.5)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 15),
                    const Center(
                      child: Text(
                        "Give Your Feedback",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B4F4F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Cook dropdown (Dynamic)
                    _label("Select Cook"),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('cooks')
                          .snapshots(),
                      builder:
                          (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        List<DropdownMenuItem<String>> cookItems =
                            snapshot.data!.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final cookName =
                              (data['displayName'] ?? 'Unknown Cook')
                                  .toString();
                          final storeName =
                              (data['businessName'] ?? 'Unknown Store')
                                  .toString();
                          final displayText = "$cookName ($storeName)";
                          final cookId = doc.id; // Use document ID as value

                          return DropdownMenuItem<String>(
                            value: cookId,
                            child: Text(displayText),
                          );
                        }).toList();

                        // Reset selection if not in list
                        if (_selectedCook != null &&
                            !cookItems
                                .any((item) => item.value == _selectedCook)) {
                          _selectedCook = null;
                        }

                        return DropdownButtonFormField<String>(
                          initialValue: _selectedCook,
                          dropdownColor: beige,
                          items: cookItems,
                          onChanged: (val) =>
                              setState(() => _selectedCook = val),
                          decoration: _inputDecoration(),
                          validator: (val) =>
                              val == null ? "Please select a cook" : null,
                          hint: const Text("Choose a cook"),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Rating stars
                    _label("Rate Your Experience"),
                    Row(
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < _rating
                                ? Icons.star
                                : Icons.star_border_outlined,
                            color: mocha,
                            size: 30,
                          ),
                          onPressed: () {
                            setState(() {
                              _rating = (index + 1).toDouble();
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    // Comments box
                    _label("Comments"),
                    TextFormField(
                      controller: _commentsController,
                      decoration: _inputDecoration().copyWith(
                        hintText: "Write about your experience...",
                      ),
                      maxLines: 4,
                      validator: (val) => val == null || val.isEmpty
                          ? "Please enter feedback"
                          : null,
                    ),
                    const SizedBox(height: 30),

                    // Submit button
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mocha,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 60),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _submitFeedback, // 5. Call the new function
                        child: const Text(
                          "Submit",
                          style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Label helper
  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 18,
        color: Color(0xFF6B4F4F),
      ),
    );
  }

  // Input decoration helper
  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: const Color.fromRGBO(255, 255, 255, 0.9),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
    );
  }
}
