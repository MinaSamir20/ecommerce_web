import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/features/orders/models/order.dart';

class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final trackingId = appState.activeTrackingOrderId;

    if (trackingId == null) {
      return _buildEmptyState(theme);
    }

    final orderIndex = appState.orders.indexWhere((o) => o.id == trackingId);
    if (orderIndex == -1) {
      return _buildEmptyState(theme);
    }

    final order = appState.orders[orderIndex];

    // Compute progress value for custom stepper
    int activeStepIndex = 0;
    if (order.status == OrderStatus.processing) {
      activeStepIndex = 1;
    } else if (order.status == OrderStatus.shipped) {
      activeStepIndex = 2;
    } else if (order.status == OrderStatus.delivered) {
      activeStepIndex = 3;
    } else if (order.status == OrderStatus.cancelled) {
      activeStepIndex = -1; // Special case
    }

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Order info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.id,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Placed on ${order.timestamp.month}/${order.timestamp.day}/${order.timestamp.year}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: order.status.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status.name.toUpperCase(),
                    style: TextStyle(
                      color: order.status.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),

            // Cancelled Alert State
            if (order.status == OrderStatus.cancelled) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.red),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'This order has been cancelled. If you believe this is an error or wish to re-order, please contact support.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.red[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Custom Stepper Visuals (Only if not cancelled)
            if (order.status != OrderStatus.cancelled) ...[
              _buildStepRow(
                context: context,
                theme: theme,
                title: 'Order Placed',
                subtitle: 'We have received your order request.',
                icon: Icons.assignment_outlined,
                isActive: activeStepIndex >= 0,
                isCompleted: activeStepIndex > 0,
                isLast: false,
              ),
              _buildStepRow(
                context: context,
                theme: theme,
                title: 'Processing',
                subtitle: 'Seller is manual processing and preparing items.',
                icon: Icons.sync,
                isActive: activeStepIndex >= 1,
                isCompleted: activeStepIndex > 1,
                isLast: false,
              ),
              _buildStepRow(
                context: context,
                theme: theme,
                title: 'Shipped',
                subtitle: 'Your order has been handed to the courier.',
                icon: Icons.local_shipping_outlined,
                isActive: activeStepIndex >= 2,
                isCompleted: activeStepIndex > 2,
                isLast: false,
              ),
              _buildStepRow(
                context: context,
                theme: theme,
                title: 'Delivered',
                subtitle: 'Order completed. Thank you for shopping with us!',
                icon: Icons.check_circle_outline,
                isActive: activeStepIndex >= 3,
                isCompleted: activeStepIndex >= 3,
                isLast: true,
              ),
              const SizedBox(height: 16),
            ],

            // Order details summary in tracking
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery Details',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('Recipient:', order.customerName),
                  const SizedBox(height: 8),
                  _buildDetailRow('Phone:', order.customerPhone),
                  const SizedBox(height: 8),
                  _buildDetailRow('Address:', order.customerAddress),
                  const SizedBox(height: 8),
                  _buildDetailRow('Payment Mode:', 'Cash on Delivery (COD)'),
                  const Divider(),
                  _buildDetailRow('Total Paid:', '\$${order.total.toStringAsFixed(2)}', isBold: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.explore_outlined,
            size: 64,
            color: theme.colorScheme.primary.withOpacity(0.4),
          ),
          const SizedBox(height: 20),
          Text(
            'Select an order to track',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Click on any order in your history on the left side to load its real-time shipping milestones here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required BuildContext context,
    required ThemeData theme,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isActive,
    required bool isCompleted,
    required bool isLast,
  }) {
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = const Color(0xFFCBD5E1); // Slate 300
    final currentColor = isCompleted
        ? Colors.green
        : (isActive ? activeColor : inactiveColor);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Indicator
          Column(
            children: [
              // Circle Node
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive ? currentColor.withOpacity(0.12) : Colors.transparent,
                  border: Border.all(
                    color: currentColor,
                    width: isActive ? 2.5 : 2,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check : icon,
                  size: 16,
                  color: currentColor,
                ),
              ),
              // Connector Line
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.green : inactiveColor,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content description
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isActive ? theme.textTheme.titleLarge?.color : inactiveColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isActive ? theme.textTheme.bodySmall?.color : inactiveColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
