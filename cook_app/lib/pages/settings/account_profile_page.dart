import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';
import '../../models/cook_user_model.dart'; // Import CookUser model

// 4a. Account Profile Page
class AccountProfilePage extends StatelessWidget {
  const AccountProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Define theme colors
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    return Scaffold(
      backgroundColor: beigeColor, // Beige background
      appBar: AppBar(
        title: const Text(
          'Kitchen Profile',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      // Use StreamBuilder to listen for real-time profile updates
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirestoreService.instance.getCookProfileStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mochaColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading profile: ${snapshot.error}',
                style: const TextStyle(color: mochaColor),
              ),
            );
          }

          // Check if data exists (it should, after successful sign-up)
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                'Cook profile data not found.',
                style: TextStyle(color: mochaColor, fontSize: 16),
              ),
            );
          }

          // Convert Firestore map to CookUser model
          final cookData = snapshot.data!.data() as Map<String, dynamic>;
          final cookUser = CookUser.fromMap(cookData, snapshot.data!.id);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Profile Header Icon
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: mochaColor,
                  backgroundImage: cookUser.imageUrl.isNotEmpty
                      ? NetworkImage(cookUser.imageUrl)
                      : null,
                  child: cookUser.imageUrl.isEmpty
                      ? Text(
                          cookUser.businessName.isNotEmpty
                              ? cookUser.businessName[0].toUpperCase()
                              : 'K',
                          style: const TextStyle(
                            color: beigeColor,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 24),

              // Cook Name
              _ProfileDetailTile(
                icon: Icons.person_outline,
                title: 'Cook Name',
                subtitle: cookUser.displayName.isNotEmpty
                    ? cookUser.displayName
                    : 'Not set',
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),

              // About Me
              _ProfileDetailTile(
                icon: Icons.info_outline,
                title: 'About Me',
                subtitle: cookUser.about.isNotEmpty
                    ? cookUser.about
                    : 'Tell customers about yourself...',
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),

              // Business Name
              _ProfileDetailTile(
                icon: Icons.storefront,
                title: 'Kitchen/Business Name',
                subtitle: cookUser.businessName,
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),

              // Email
              _ProfileDetailTile(
                icon: Icons.email_outlined,
                title: 'Contact Email',
                subtitle: cookUser.email,
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),

              // Address
              _ProfileDetailTile(
                icon: Icons.location_on_outlined,
                title: 'Address',
                subtitle: cookUser.address.isEmpty
                    ? 'Not set (Tap edit to add)'
                    : cookUser.address,
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),

              // Phone Number
              _ProfileDetailTile(
                icon: Icons.phone_outlined,
                title: 'Phone Number',
                subtitle: cookUser.phone.isEmpty
                    ? 'Not set (Tap edit to add)'
                    : cookUser.phone,
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),

              // Rating (Read-only, updated by customer reviews)
              _ProfileDetailTile(
                icon: Icons.star_rate_rounded,
                title: 'Current Rating',
                subtitle:
                    '${cookUser.rating.toStringAsFixed(1)} / 5.0 (${cookUser.orderCount} Orders)',
                mochaColor: mochaColor,
                accentColor: accentColor,
              ),
              const Divider(color: accentColor, thickness: 0.5),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showEditProfileDialog(context);
        },
        backgroundColor: mochaColor,
        foregroundColor: beigeColor,
        icon: const Icon(Icons.edit),
        label: const Text('Edit Details'),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) async {
    final firestoreService = FirestoreService.instance;
    final user = await firestoreService.getCookProfileStream().first;
    if (!user.exists) return;

    final data = user.data() as Map<String, dynamic>;
    final cookUser = CookUser.fromMap(data, user.id);

    final nameController = TextEditingController(text: cookUser.displayName);
    final aboutController = TextEditingController(text: cookUser.about);
    final businessController = TextEditingController(text: cookUser.businessName);
    final addressController = TextEditingController(text: cookUser.address);
    final phoneController = TextEditingController(text: cookUser.phone);
    final imageController = TextEditingController(text: cookUser.imageUrl);

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'Profile Image URL'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Cook Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: aboutController,
                  decoration: const InputDecoration(labelText: 'About Me'),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: businessController,
                  decoration: const InputDecoration(labelText: 'Business Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await firestoreService.updateCookProfile(
                    cookName: nameController.text.trim(),
                    about: aboutController.text.trim(),
                    businessName: businessController.text.trim(),
                    address: addressController.text.trim(),
                    phone: phoneController.text.trim(),
                    imageUrl: imageController.text.trim(),
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated!')),
                    );
                  }
                } catch (e) {
                  debugPrint('Error updating profile: $e');
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

// Helper Widget to standardize the appearance of profile fields
class _ProfileDetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color mochaColor;
  final Color accentColor;

  const _ProfileDetailTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.mochaColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: mochaColor),
      title: Text(title, style: TextStyle(color: accentColor, fontSize: 14)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: mochaColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}
