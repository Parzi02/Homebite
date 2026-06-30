import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../services/firestore_service.dart';
import '../../providers/menu_provider.dart';
import '../../models/cook_user_model.dart';
import '../../models/food_item_model.dart';

// 3b. Analytics Page
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  // Define theme colors
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);
  static const accentColor = Color(0xFF8D6E63);

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeColor, // Beige background
      appBar: AppBar(
        title: const Text(
          'Analytics Dashboard',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      // StreamBuilder to fetch Cook Profile AND Orders
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirestoreService.instance.getCookProfileStream(),
        builder: (context, profileSnapshot) {
          if (profileSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mochaColor),
            );
          }

          CookUser? cookUser;
          if (profileSnapshot.hasData && profileSnapshot.data!.exists) {
            final cookData =
                profileSnapshot.data!.data() as Map<String, dynamic>;
            cookUser = CookUser.fromMap(cookData, profileSnapshot.data!.id);
          }

          // Nested StreamBuilder for Orders to calculate "Items Sold"
          return StreamBuilder<QuerySnapshot>(
            stream: FirestoreService.instance.getAllOrdersStream(),
            builder: (context, orderSnapshot) {
              if (orderSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: mochaColor),
                );
              }

              final orders = orderSnapshot.data?.docs ?? [];
              
              // Sort orders client-side since we removed the orderBy clause
              orders.sort((a, b) {
                final dataA = a.data() as Map<String, dynamic>;
                final dataB = b.data() as Map<String, dynamic>;
                final timeA = dataA['orderTime'] is Timestamp ? (dataA['orderTime'] as Timestamp).toDate() : DateTime(0);
                final timeB = dataB['orderTime'] is Timestamp ? (dataB['orderTime'] as Timestamp).toDate() : DateTime(0);
                return timeB.compareTo(timeA); // Descending
              });

              // Calculate Sales Map: ItemName -> Quantity
              final Map<String, int> itemSales = {};
              double calculatedTotalEarnings = 0.0;
              int completedOrderCount = 0;
              
              for (var orderDoc in orders) {
                final data = orderDoc.data() as Map<String, dynamic>;
                final status = data['status'] ?? '';
                
                // Only count COMPLETED or DELIVERED orders for analytics
                if (status == 'delivered' || status == 'completed') {
                  completedOrderCount++;
                  final orderTotal = (data['total'] as num?)?.toDouble() ?? 0.0;
                  calculatedTotalEarnings += orderTotal;

                  final items = (data['items'] as List<dynamic>?) ?? [];
                  for (var item in items) {
                    final name = item['name'] ?? 'Unknown';
                    final qty = (item['quantity'] as num?)?.toInt() ?? 1;
                    itemSales[name] = (itemSales[name] ?? 0) + qty;
                  }
                }
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Stat Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total Earnings',
                          _formatCurrency(calculatedTotalEarnings), // Calculated from orders
                          Icons.attach_money,
                          Colors.green.shade800,
                          mochaColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Total Orders',
                          completedOrderCount.toString(), // Calculated from orders
                          Icons.receipt_long,
                          const Color(0xFF1565C0),
                          mochaColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section Title
                  const Text(
                    'Menu Performance',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: mochaColor,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Top Items List - Pass the calculated sales map
                  _TopItemsList(
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                    itemSales: itemSales,
                  ),
                  const SizedBox(height: 24),

                  // Section Title: Recent Orders
                  const Text(
                    'Recent Orders',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: mochaColor,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Recent Orders List
                  _RecentOrdersList(
                    orders: orders,
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color textColor,
  ) {
    return Card(
      elevation: 4,
      shadowColor: textColor.withOpacity(0.2),
      color: const Color(0xFFEFEBE9), // Very light brown/grey
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, size: 28, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: textColor.withOpacity(0.7),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widget to display the streaming list of menu items
class _TopItemsList extends StatelessWidget {
  final Color mochaColor;
  final Color accentColor;
  final Map<String, int> itemSales; // Added sales map

  const _TopItemsList({
    required this.mochaColor,
    required this.accentColor,
    required this.itemSales,
  });

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);

    return StreamBuilder<List<MenuItem>>(
      stream: menuProvider.menuStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AnalyticsPage.mochaColor),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error loading menu: ${snapshot.error}',
              style: const TextStyle(color: AnalyticsPage.mochaColor),
            ),
          );
        }

        final topItems = snapshot.data ?? [];

        if (topItems.isEmpty) {
          return const Center(
            child: Text(
              'Add items to your menu to see analytics.',
              style: TextStyle(color: AnalyticsPage.accentColor),
            ),
          );
        }

        // Sort items by sales count (descending)
        topItems.sort((a, b) {
          final soldA = itemSales[a.name] ?? 0;
          final soldB = itemSales[b.name] ?? 0;
          return soldB.compareTo(soldA);
        });

        return Card(
          elevation: 0,
          color: Colors.white.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: topItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == topItems.length - 1;
              final soldCount = itemSales[item.name] ?? 0; // Real data

              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFFFFCCBC,
                        ), // Light orange/mocha tint
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: Color(0xFFD84315), // Deep Orange
                        size: 20,
                      ),
                    ),
                    title: Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: mochaColor,
                      ),
                    ),
                    subtitle: Text(
                      'Price: ₹${item.price.toStringAsFixed(2)}',
                      style: TextStyle(color: accentColor),
                    ),
                    trailing: Text(
                      '$soldCount sold', // Real data
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: mochaColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: accentColor.withOpacity(0.3),
                      indent: 16,
                      endIndent: 16,
                    ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _RecentOrdersList extends StatelessWidget {
  final List<QueryDocumentSnapshot> orders;
  final Color mochaColor;
  final Color accentColor;

  const _RecentOrdersList({
    required this.orders,
    required this.mochaColor,
    required this.accentColor,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    // Filter for completed orders only
    final completedOrders = orders.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] ?? '';
      return status == 'delivered' || status == 'completed';
    }).toList();

    if (completedOrders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No completed orders yet.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      color: Colors.white.withOpacity(0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: completedOrders.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final customerName = data['customerName'] ?? 'Unknown';
          final total = (data['total'] as num?)?.toDouble() ?? 0.0;
          final date = data['orderTime'] is Timestamp
              ? (data['orderTime'] as Timestamp).toDate()
              : DateTime.now();
          final isLast = doc.id == completedOrders.last.id;

          return Column(
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: mochaColor.withOpacity(0.1),
                  child: Icon(Icons.receipt, color: mochaColor, size: 20),
                ),
                title: Text(
                  customerName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: mochaColor,
                  ),
                ),
                subtitle: Text(
                  _formatDate(date),
                  style: TextStyle(color: accentColor),
                ),
                trailing: Text(
                  '₹${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                    fontSize: 16,
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  color: accentColor.withOpacity(0.3),
                  indent: 16,
                  endIndent: 16,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
