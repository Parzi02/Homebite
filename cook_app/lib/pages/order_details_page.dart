import 'package:flutter/material.dart';
// Corrected model imports
import '../models/order_model.dart';

// 1b & 1c. Order Details Page (Combined for different states)
class OrderDetailsPage extends StatelessWidget {
  final FoodOrder order;

  const OrderDetailsPage({super.key, required this.order});

  // Define theme colors statically for consistent use
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);
  static const accentColor = Color(0xFF8D6E63);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: Text(
          'Order #${order.id.substring(0, 6)}', // Use truncated ID for cleaner UI
          style: const TextStyle(
            color: mochaColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Status Indicator
            Center(child: _buildStatusIndicator(order.status)),
            const SizedBox(height: 24),

            _buildSectionHeader('Customer & Time'),
            Card(
              elevation: 0,
              color: Colors.white.withOpacity(0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: mochaColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_outline, color: mochaColor),
                ),
                title: Text(
                  order.customerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: mochaColor,
                  ),
                ),
                subtitle: Text(
                  'Ordered at: ${_formatDateTime(order.orderTime)}',
                  style: const TextStyle(color: accentColor),
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (order.specialInstructions.isNotEmpty) ...[
              _buildSectionHeader('Special Instructions'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1), // Light Amber/Cream
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFFB74D),
                    width: 1,
                  ), // Orange/Amber border
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFE65100), // Dark Orange
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Important Note",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: const Color(0xFFE65100).withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.specialInstructions,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF3E2723), // Dark Brown text
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            _buildSectionHeader('Order Items'),
            Card(
              elevation: 0,
              color: Colors.white.withOpacity(0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.items.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: accentColor.withOpacity(0.2),
                  indent: 16,
                  endIndent: 16,
                ),
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: mochaColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${item.quantity}x',
                        style: const TextStyle(
                          color: beigeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: mochaColor,
                      ),
                    ),
                    subtitle: item.customizations.isNotEmpty
                        ? Text(
                            'Custom: ${item.customizations}',
                            style: const TextStyle(
                              color: accentColor,
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        : null,
                    trailing: Text(
                      '₹${(item.price * item.quantity).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: mochaColor,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Total Summary
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  'Total: ₹${order.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: mochaColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // Action Buttons at the bottom
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.5),
          border: const Border(top: BorderSide(color: Colors.black12)),
        ),
        child: SafeArea(child: _buildActionButtons(context)),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: mochaColor.withOpacity(0.7),
          fontSize: 13,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(OrderStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case OrderStatus.pending:
        color = Colors.blue.shade700;
        text = 'New Order - Awaiting Acceptance';
        icon = Icons.notification_important_outlined;
        break;
      case OrderStatus.inProgress:
        color = Colors.orange.shade700;
        text = 'In Progress - Preparing Food';
        icon = Icons.access_time_filled;
        break;
      case OrderStatus.readyForPickup:
        color = Colors.green.shade700;
        text = 'Ready for Pickup';
        icon = Icons.check_circle_outline;
        break;
      case OrderStatus.rejected:
        color = Colors.red.shade700;
        text = 'Rejected';
        icon = Icons.cancel_outlined;
        break;
      case OrderStatus.completed:
        color = Colors.grey.shade700;
        text = 'Completed';
        icon = Icons.task_alt;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // --- Action Button Builders ---

  Widget _buildActionButtons(BuildContext context) {
    switch (order.status) {
      case OrderStatus.pending:
        return _buildPendingActions(context);
      case OrderStatus.inProgress:
        return _buildInProgressActions(context);
      case OrderStatus.readyForPickup:
        // Ready orders show confirmation button to mark as COMPLETED
        return _buildReadyActions(context);
      default:
        return _buildFinalStatusMessage(order.status);
    }
  }

  Widget _buildPendingActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              // Confirm rejection before popping
              _showConfirmationDialog(
                context,
                title: 'Reject Order?',
                content:
                    'Are you sure you want to reject this order? This cannot be undone.',
                onConfirm: () => Navigator.pop(context, OrderStatus.rejected),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red[700],
              side: BorderSide(color: Colors.red[300]!),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Reject'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context, OrderStatus.inProgress);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: mochaColor,
              foregroundColor: beigeColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Accept Order',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInProgressActions(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer_outlined, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              // NOTE: Actual prep time countdown timer logic would be implemented here
              Text(
                'Estimated Prep Time: ${order.prepTime} mins',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context, OrderStatus.readyForPickup);
          },
          icon: const Icon(Icons.check_circle_outline),
          label: const Text(
            'Mark Ready for Pickup',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[700],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadyActions(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFinalStatusMessage(OrderStatus.readyForPickup),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () {
            // Confirm completion before popping
            _showConfirmationDialog(
              context,
              title: 'Order Completed?',
              content: 'Confirm that the customer has picked up the order.',
              onConfirm: () => Navigator.pop(context, OrderStatus.completed),
            );
          },
          icon: const Icon(Icons.delivery_dining),
          label: const Text(
            'Confirm Pickup/Completion/Delivery',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: mochaColor,
            foregroundColor: beigeColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinalStatusMessage(OrderStatus status) {
    if (status == OrderStatus.readyForPickup) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delivery_dining, size: 40, color: Colors.green),
            const SizedBox(height: 8),
            const Text(
              'Awaiting Customer Pickup',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'The order is finished and ready at the counter.',
              style: TextStyle(
                color: mochaColor.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    // For Rejected or Completed orders that shouldn't show actions
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: status == OrderStatus.rejected
            ? Colors.red.withOpacity(0.1)
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(
          status == OrderStatus.rejected
              ? 'Order was REJECTED.'
              : 'Order marked COMPLETED.',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: status == OrderStatus.rejected
                ? Colors.red
                : Colors.grey.shade700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  void _showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close dialog
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: title.contains('Reject')
                  ? Colors.red
                  : Colors.green,
            ),
            child: Text(
              title.contains('Reject') ? 'Confirm Reject' : 'Confirm',
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')} (${time.day}/${time.month})';
  }
}
