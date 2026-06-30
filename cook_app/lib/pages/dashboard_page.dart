import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

// Providers & Services
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../auth/auth_service.dart'; // For logout

// Models
import '../models/order_model.dart';
import '../models/cook_user_model.dart';

// Pages
import 'analytics_page.dart';
import 'settings/account_profile_page.dart';
import 'settings/store_status_page.dart';
import 'settings/earnings_page.dart';
import 'settings/help_support_page.dart';
import 'settings/reviews_page.dart';
import 'chat_page.dart';

// WIDGETS
import '../widgets/order_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Theme Colors
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Uses OrderProvider to update status in Firestore
  Future<void> _updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final provider = context.read<OrderProvider>();
    try {
      switch (newStatus) {
        case OrderStatus.inProgress:
          await provider.acceptOrder(orderId);
          break;
        case OrderStatus.readyForPickup:
          await provider.markOrderAsReady(orderId);
          break;
        case OrderStatus.completed:
          await provider.completeOrder(orderId);
          break;
        case OrderStatus.rejected:
          await provider.rejectOrder(orderId);
          break;
        case OrderStatus.pending:
          break;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating order: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: Text(
          'Dashboard',//(${FirebaseAuth.instance.currentUser?.uid.substring(0, 5) ?? "N/A"})
          style: const TextStyle(color: mochaColor, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('chats')
                .where('users', arrayContains: FirebaseAuth.instance.currentUser?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              final hasUnreadChats = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
              
              return IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.chat, color: mochaColor),
                    if (hasUnreadChats)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChatListPage()),
                  );
                },
              );
            },
          ),
          // DYNAMIC Online Status Toggle
          _OnlineStatusToggle(
            onToggle: (value) =>
                FirestoreService.instance.toggleStoreStatus(value),
          ),
        ],
      ),
      // Drawer uses AuthProvider to display Business Name
      drawer: _buildDrawer(context),

      // Main body listens to the OrderProvider stream
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          return StreamBuilder<List<FoodOrder>>(
            stream: orderProvider.activeOrdersStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: mochaColor),
                );
              }

              // --- UPDATED ERROR HANDLING ---
              if (snapshot.hasError) {
                // Log the error to the console so the developer (you) can still
                // find the link to create the missing index.
                debugPrint("Error fetching orders: ${snapshot.error}");

                // Return the UI with an empty list, effectively showing "No Orders"
                // instead of the red error text.
                return _buildTabsContent([], mochaColor);
              }

              final allOrders = snapshot.data ?? [];
              return _buildTabsContent(allOrders, mochaColor);
            },
          );
        },
      ),
    );
  }

  Widget _buildTabsContent(List<FoodOrder> allOrders, Color mochaColor) {
    final pendingOrders = allOrders
        .where((o) => o.status == OrderStatus.pending)
        .toList();
    final inProgressOrders = allOrders
        .where((o) => o.status == OrderStatus.inProgress)
        .toList();
    final readyOrders = allOrders
        .where((o) => o.status == OrderStatus.readyForPickup)
        .toList();

    return Column(
      children: [
        Container(
          color: Colors.transparent,
          child: TabBar(
            controller: _tabController,
            labelColor: mochaColor,
            unselectedLabelColor: Colors.grey,
            indicatorColor: mochaColor,
            indicatorWeight: 3,
            tabs: [
              _buildTab('New', pendingOrders.length, Colors.blue),
              _buildTab('Kitchen', inProgressOrders.length, Colors.orange),
              _buildTab('Ready', readyOrders.length, Colors.green),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              OrderListView(
                orders: pendingOrders,
                onUpdateOrder: _updateOrderStatus,
              ),
              OrderListView(
                orders: inProgressOrders,
                onUpdateOrder: _updateOrderStatus,
              ),
              OrderListView(
                orders: readyOrders,
                onUpdateOrder: _updateOrderStatus,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String title, int count, Color color) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(fontSize: 13)),
          if (count > 0) ...[
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 10,
              backgroundColor: color,
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Drawer for Navigation - Uses AuthProvider
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: beigeColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Consumer<AuthProvider>(
            builder: (context, auth, child) {
              final businessName = auth.businessName ?? 'Loading Kitchen...';
              return DrawerHeader(
                decoration: const BoxDecoration(color: mochaColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 30,
                      child: Text(
                        businessName.isNotEmpty
                            ? businessName[0].toUpperCase()
                            : 'K',
                        style: const TextStyle(
                          fontSize: 30,
                          color: mochaColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      businessName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          _buildDrawerItem(
            Icons.dashboard,
            'Dashboard',
            null, // Stays on Dashboard
            context,
          ),
          _buildDrawerItem(
            Icons.restaurant_menu,
            'Menu Management',
            null,
            context,
          ),
          _buildDrawerItem(
            Icons.analytics_outlined,
            'Analytics',
            const AnalyticsPage(),
            context,
          ),
          _buildDrawerItem(
            Icons.star_outline,
            'Reviews',
            const ReviewsPage(),
            context,
          ),
          _buildDrawerItem(
            Icons.chat,
            'Messages',
            const ChatListPage(),
            context,
          ),
          Divider(color: mochaColor.withOpacity(0.2)),
          _buildDrawerItem(
            Icons.storefront,
            'Store Status',
            const StoreStatusPage(),
            context,
          ),
          _buildDrawerItem(
            Icons.account_balance_wallet_outlined,
            'Earnings',
            const EarningsPage(),
            context,
          ),
          _buildDrawerItem(
            Icons.person_outline,
            'Profile',
            const AccountProfilePage(),
            context,
          ),
          _buildDrawerItem(
            Icons.help_outline,
            'Help & Support',
            const HelpSupportPage(),
            context,
          ),
          Divider(color: mochaColor.withOpacity(0.2)),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              AuthService.instance.signOut();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    Widget? page,
    BuildContext context,
  ) {
    return ListTile(
      leading: Icon(icon, color: mochaColor),
      title: Text(title, style: const TextStyle(color: mochaColor)),
      onTap: () {
        Navigator.pop(context); // Close drawer
        if (page != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        }
      },
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER WIDGETS
// -----------------------------------------------------------------------------

class OrderListView extends StatelessWidget {
  final List<FoodOrder> orders;
  final Function(String, OrderStatus) onUpdateOrder;

  const OrderListView({
    super.key,
    required this.orders,
    required this.onUpdateOrder,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 60, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No orders here.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return OrderCard(order: order, onUpdateOrder: onUpdateOrder);
      },
    );
  }
}

// -----------------------------------------------------------------------------
// DYNAMIC ONLINE STATUS WIDGET
// -----------------------------------------------------------------------------

class _OnlineStatusToggle extends StatelessWidget {
  final ValueChanged<bool> onToggle;

  const _OnlineStatusToggle({required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirestoreService.instance.getCookProfileStream(),
      builder: (context, snapshot) {
        bool isOnline = false;
        if (snapshot.hasData && snapshot.data!.exists) {
          final cookData = snapshot.data!.data() as Map<String, dynamic>;
          final cookUser = CookUser.fromMap(cookData, snapshot.data!.id);
          isOnline = cookUser.isOnline;
        }

        final color = isOnline ? Colors.green : Colors.red.shade400;
        final text = isOnline ? 'Online' : 'Closed';
        final icon = isOnline ? Icons.circle : Icons.pause_circle_outline;

        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(isOnline ? 'Go Offline?' : 'Go Online?'),
                content: Text(
                  isOnline
                      ? 'Closing the store will stop new orders immediately.'
                      : 'Going online will make your menu visible to customers.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      onToggle(!isOnline);
                      Navigator.of(ctx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isOnline ? Colors.red : Colors.green,
                    ),
                    child: Text(isOnline ? 'Go Offline' : 'Go Online'),
                  ),
                ],
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 10),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

int min(int a, int b) => a < b ? a : b;
