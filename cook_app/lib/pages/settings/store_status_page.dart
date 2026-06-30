import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/cook_user_model.dart';
import '../../services/firestore_service.dart';

// 2b. Store Status & Hours Page
class StoreStatusPage extends StatelessWidget {
  const StoreStatusPage({super.key});

  // Define theme colors
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);
  static const accentColor = Color(0xFF8D6E63);

  // Helper function to handle the switch toggle
  void _toggleStoreStatus(BuildContext context, bool value) async {
    try {
      // Calls the Firestore Service to persist the change
      await FirestoreService.instance.toggleStoreStatus(value);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Store is now OPEN for new orders.'
                : 'Store has been CLOSED.',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: value ? Colors.green : mochaColor,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Helper widget to build consistent list tiles for hours
  Widget _buildHoursTile(String day, String time) {
    return ListTile(
      leading: const Icon(Icons.access_time, color: accentColor, size: 20),
      title: Text(
        day,
        style: const TextStyle(color: mochaColor, fontWeight: FontWeight.w600),
      ),
      trailing: Text(
        time,
        style: const TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // StreamBuilder to fetch Cook Profile and the isOnline status
    return StreamBuilder<DocumentSnapshot>(
      stream: FirestoreService.instance.getCookProfileStream(),
      builder: (context, snapshot) {
        bool isStoreOpen = false;

        if (snapshot.hasData && snapshot.data!.exists) {
          final cookData = snapshot.data!.data() as Map<String, dynamic>;
          final cookUser = CookUser.fromMap(cookData, snapshot.data!.id);
          isStoreOpen = cookUser.isOnline;
        }

        // --- UI Structure ---
        return Scaffold(
          backgroundColor: beigeColor, // Beige background
          appBar: AppBar(
            title: const Text(
              'Store Status & Hours',
              style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: mochaColor),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Loading Indicator (Show only if waiting for initial data)
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(color: mochaColor),
                  ),
                ),

              // Store Status Switch Card (Reads and writes to Firestore)
              Card(
                elevation: 2,
                color: Colors.white.withOpacity(0.8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: SwitchListTile(
                    activeThumbColor: Colors.green,
                    inactiveThumbColor: Colors.red.shade300,
                    inactiveTrackColor: Colors.red.shade100,
                    title: const Text(
                      'Accepting Orders',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: mochaColor,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        isStoreOpen
                            ? 'Your kitchen is currently OPEN.'
                            : 'Your kitchen is currently CLOSED.',
                        style: const TextStyle(color: accentColor),
                      ),
                    ),
                    value: isStoreOpen, // Read from Firestore
                    onChanged: (value) => _toggleStoreStatus(
                      context,
                      value,
                    ), // Write to Firestore
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isStoreOpen
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isStoreOpen
                            ? Icons.storefront
                            : Icons.storefront_outlined,
                        color: isStoreOpen ? Colors.green : Colors.red,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Hours Section Title
              const Padding(
                padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
                child: Text(
                  'Regular Business Hours',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: mochaColor,
                  ),
                ),
              ),

              // Business Hours List (Static for now, but ready for future dynamic implementation)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: Colors.white.withOpacity(0.6),
                elevation: 0,
                child: Column(
                  children: [
                    _buildHoursTile('Monday - Friday', '9:00 AM - 10:00 PM'),
                    const Divider(height: 1, color: accentColor),
                    _buildHoursTile('Saturday', '10:00 AM - 11:00 PM'),
                    const Divider(height: 1, color: accentColor),
                    _buildHoursTile('Sunday', '12:00 PM - 8:00 PM'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Edit Button
              Center(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Hours editing coming soon!'),
                        backgroundColor: mochaColor,
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: mochaColor,
                    side: const BorderSide(color: mochaColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.edit_calendar_outlined),
                  label: const Text(
                    'Edit Hours',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
