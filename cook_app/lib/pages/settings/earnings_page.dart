import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';

// --- Mock Data Structure (for Payout History) ---
class Payout {
  final String id;
  final double amount;
  final DateTime date;
  final String accountTail;

  Payout({
    required this.id,
    required this.amount,
    required this.date,
    required this.accountTail,
  });
}

// Mock Payout List
final List<Payout> _mockPayouts = [
  Payout(
    id: 'P001',
    amount: 850.20,
    date: DateTime.now().subtract(const Duration(days: 20)),
    accountTail: '1234',
  ),
  Payout(
    id: 'P002',
    amount: 912.75,
    date: DateTime.now().subtract(const Duration(days: 40)),
    accountTail: '5678',
  ),
  Payout(
    id: 'P003',
    amount: 720.50,
    date: DateTime.now().subtract(const Duration(days: 60)),
    accountTail: '1234',
  ),
];
// ------------------------------------------------

// 3a. Earnings & Payouts Page
class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  // Define theme colors
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);
  static const accentColor = Color(0xFF8D6E63);

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeColor, // Beige background
      appBar: AppBar(
        title: const Text(
          'Earnings & Payouts',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      // StreamBuilder to fetch ALL Orders (for dynamic balance calculation)
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.instance.getAllOrdersStream(),
        builder: (context, ordersSnapshot) {
          if (ordersSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mochaColor),
            );
          }

          if (ordersSnapshot.hasError) {
            return Center(
              child: Text(
                'Error loading orders: ${ordersSnapshot.error}',
                style: const TextStyle(color: mochaColor),
              ),
            );
          }

          final orders = ordersSnapshot.data?.docs ?? [];

          // Nested StreamBuilder for Payouts
          return StreamBuilder<QuerySnapshot>(
            stream: FirestoreService.instance.getPayoutsStream(),
            builder: (context, payoutsSnapshot) {
              if (payoutsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: mochaColor),
                );
              }

              final payouts = payoutsSnapshot.data?.docs ?? [];

              // --- DYNAMIC BALANCE CALCULATION ---
              double totalEarnings = 0.0;
              int completedOrdersCount = 0;

              // 1. Sum up all completed/delivered orders
              for (var order in orders) {
                final data = order.data() as Map<String, dynamic>;
                final status = data['status'];
                if (status == 'delivered' || status == 'completed') {
                  final total = (data['total'] as num?)?.toDouble() ?? 0.0;
                  totalEarnings += total;
                  completedOrdersCount++;
                }
              }

              // 2. Sum up all payouts
              double totalPayouts = 0.0;
              for (var payout in payouts) {
                final data = payout.data() as Map<String, dynamic>;
                final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
                totalPayouts += amount;
              }

              // 3. Calculate Available Balance
              final double currentAvailableBalance =
                  totalEarnings - totalPayouts;

              return _buildContent(
                context,
                currentAvailableBalance,
                completedOrdersCount,
                payouts,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    double currentEarnings,
    int orderCount,
    List<QueryDocumentSnapshot> payouts,
  ) {
    // Client-side sort for payouts
    payouts.sort((a, b) {
      final dataA = a.data() as Map<String, dynamic>;
      final dataB = b.data() as Map<String, dynamic>;
      final dateA = dataA['date'] is Timestamp
          ? (dataA['date'] as Timestamp).toDate()
          : DateTime(0);
      final dateB = dataB['date'] is Timestamp
          ? (dataB['date'] as Timestamp).toDate()
          : DateTime(0);
      return dateB.compareTo(dateA);
    });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Earnings Summary Card
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: const Color(0xFFD7CCC8), // Light Brown/Mocha tint for contrast
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Text(
                  'Current Available Balance',
                  style: TextStyle(
                    fontSize: 16,
                    color: mochaColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _formatCurrency(currentEarnings),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: mochaColor,
                  ),
                ),
                Text(
                  'Based on $orderCount completed orders.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: accentColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: currentEarnings > 0
                      ? () => _showPayoutDialog(context, currentEarnings)
                      : null, // Disable if no balance
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mochaColor,
                    foregroundColor: beigeColor,
                    disabledBackgroundColor: mochaColor.withOpacity(0.5),
                    disabledForegroundColor: beigeColor.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: const Text('Request Payout'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // History Section Header
        const Text(
          'Payout History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: mochaColor,
          ),
        ),
        const SizedBox(height: 12),

        // Payout History List
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.white.withOpacity(
            0.6,
          ), // Slightly transparent white for list bg
          elevation: 0,
          child: Column(
            children: [
              if (payouts.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No payouts recorded yet.',
                      style: TextStyle(color: accentColor),
                    ),
                  ),
                )
              else
                ...payouts.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
                  final date = data['date'] is Timestamp
                      ? (data['date'] as Timestamp).toDate()
                      : DateTime.now();
                  final accountTail = data['accountTail'] ?? '****';

                  return Column(
                    children: [
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE8F5E9), // Light green bg
                          child: Icon(Icons.check_circle, color: Colors.green),
                        ),
                        title: Text(
                          'Payout to ...$accountTail',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: mochaColor,
                          ),
                        ),
                        subtitle: Text(
                          _formatDate(date),
                          style: const TextStyle(color: accentColor),
                        ),
                        trailing: Text(
                          _formatCurrency(amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: mochaColor,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (doc.id != payouts.last.id)
                        const Divider(height: 1, color: accentColor),
                    ],
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  void _showPayoutDialog(BuildContext context, double maxAmount) {
    final TextEditingController amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Request Payout',
            style: TextStyle(color: mochaColor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Available Balance: ${_formatCurrency(maxAmount)}'),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount to Withdraw',
                  prefixText: '₹',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: accentColor)),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text);
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid amount'),
                    ),
                  );
                  return;
                }
                if (amount > maxAmount) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Insufficient balance')),
                  );
                  return;
                }

                Navigator.pop(context); // Close dialog
                try {
                  await FirestoreService.instance.requestPayout(amount);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Payout of ${_formatCurrency(amount)} requested successfully!',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: mochaColor),
              child: const Text('Confirm', style: TextStyle(color: beigeColor)),
            ),
          ],
        );
      },
    );
  }
}
