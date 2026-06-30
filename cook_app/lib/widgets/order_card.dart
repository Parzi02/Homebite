import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../pages/order_details_page.dart'; // Required for navigation (must be available in the main app context)

class OrderCard extends StatelessWidget {
  final FoodOrder order;
  final Function(String, OrderStatus) onUpdateOrder;

  const OrderCard({
    super.key,
    required this.order,
    required this.onUpdateOrder,
  });

  // Simple time formatter helper
  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} hr ago';
    } else {
      return '${time.day}/${time.month}';
    }
  }

  // Simple currency formatter helper
  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  // Need to define min function here as it's used inside the widget
  int min(int a, int b) => a < b ? a : b;

  @override
  Widget build(BuildContext context) {
    const mochaColor = Color(0xFF4E342E);
    const accentColor = Color(0xFF8D6E63);

    return Card(
      elevation: 2,
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          // Navigate to Order Details, expecting a new status back
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailsPage(order: order),
            ),
          );
          if (result != null && result is OrderStatus) {
            onUpdateOrder(order.id, result);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: mochaColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.receipt_long,
                          size: 20,
                          color: mochaColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '#${order.id.substring(0, min(order.id.length, 6))}', // Short ID
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: mochaColor,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _formatTime(order.orderTime),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Divider(),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: accentColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    order.customerName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: mochaColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Display List of Items
              ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.restaurant,
                          size: 16,
                          color: accentColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${item.quantity}x ${item.name}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: mochaColor,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          _formatCurrency(item.price * item.quantity),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Total: ${_formatCurrency(order.totalPrice)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: mochaColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              if (order.specialInstructions.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange.shade800,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Note: ${order.specialInstructions}',
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
