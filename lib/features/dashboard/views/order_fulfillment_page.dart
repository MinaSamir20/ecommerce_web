import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/features/orders/models/order.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';

class OrderFulfillmentPage extends StatelessWidget {
  const OrderFulfillmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final orders = appState.orders;

    final double padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 32.0);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Order Fulfillment Hub',
              style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Review incoming orders and update delivery milestones. Changes reflect on customer profiles instantly.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.disabledColor),
            ),
            const SizedBox(height: 28),

            // Orders list container
            Expanded(
              child: orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 48, color: theme.disabledColor),
                          const SizedBox(height: 12),
                          const Text('No orders recorded yet.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : context.isDesktop
                      ? _buildDesktopOrdersTable(context, orders, appState, theme)
                      : _buildMobileOrdersList(context, orders, appState, theme),
            ),
          ],
        ),
      ),
    );
  }

  // --- Desktop Table ---
  Widget _buildDesktopOrdersTable(
    BuildContext context,
    List<OrderModel> orders,
    AppState appState,
    ThemeData theme,
  ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SizedBox(
          width: double.infinity,
          child: DataTable(
            horizontalMargin: 24,
            columnSpacing: 24,
            headingRowColor: MaterialStateProperty.all(const Color(0xFFF8FAFC)),
            columns: const [
              DataColumn(label: Text('Order ID', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Customer', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Items Summary', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Tracking Status Dropdown', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: orders.map((order) {
              return DataRow(
                cells: [
                  // Order ID
                  DataCell(
                    Text(
                      order.id,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Customer name
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(order.customerPhone, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ),
                  // Date
                  DataCell(
                    Text(
                      '${order.timestamp.month}/${order.timestamp.day}/${order.timestamp.year} at ${order.timestamp.hour}:${order.timestamp.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  // Items summary description
                  DataCell(
                    Tooltip(
                      message: order.items.map((i) => '${i.product.title} (x${i.quantity})').join(', '),
                      child: Text(
                        order.items.map((i) => '${i.product.title} (x${i.quantity})').join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  // Total price
                  DataCell(
                    Text(
                      '\$${order.total.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  // Dropdown Action
                  DataCell(
                    DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<OrderStatus>(
                        value: order.status,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: InputBorder.none,
                          fillColor: Colors.transparent,
                        ),
                        onChanged: (newStatus) {
                          if (newStatus != null && newStatus != order.status) {
                            appState.updateOrderStatus(order.id, newStatus);
                          }
                        },
                        items: OrderStatus.values.map((status) {
                          return DropdownMenuItem<OrderStatus>(
                            value: status,
                            child: Row(
                              children: [
                                Icon(status.icon, size: 16, color: status.color),
                                const SizedBox(width: 8),
                                Text(
                                  status.name,
                                  style: TextStyle(
                                    color: status.color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // --- Mobile Cards Layout ---
  Widget _buildMobileOrdersList(
    BuildContext context,
    List<OrderModel> orders,
    AppState appState,
    ThemeData theme,
  ) {
    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.id,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      '\$${order.total.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Text('Customer: ${order.customerName} (${order.customerPhone})', style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 4),
                Text('Address: ${order.customerAddress}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Text(
                  'Items: ${order.items.map((i) => '${i.product.title} (x${i.quantity})').join(', ')}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 16),
                const Text('Fulfillment Status:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 8),
                DropdownButtonFormField<OrderStatus>(
                  value: order.status,
                  onChanged: (newStatus) {
                    if (newStatus != null && newStatus != order.status) {
                      appState.updateOrderStatus(order.id, newStatus);
                    }
                  },
                  items: OrderStatus.values.map((status) {
                    return DropdownMenuItem<OrderStatus>(
                      value: status,
                      child: Row(
                        children: [
                          Icon(status.icon, size: 18, color: status.color),
                          const SizedBox(width: 12),
                          Text(
                            status.name,
                            style: TextStyle(
                              color: status.color,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
