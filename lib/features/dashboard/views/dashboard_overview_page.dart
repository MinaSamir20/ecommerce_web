import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/features/orders/models/order.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';

class DashboardOverviewPage extends StatelessWidget {
  const DashboardOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);

    final double padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 32.0);

    // Analytical metrics
    final totalProducts = appState.totalProductsCount;
    final activeOrders = appState.activeOrdersCount;
    final totalOrders = appState.totalOrdersCount;
    final revenue = appState.totalRevenue;

    // Grid layout for cards
    final int crossAxisCount = context.responsiveValue(mobile: 1, tablet: 2, desktop: 4);
    final double cardAspectRatio = context.responsiveValue(mobile: 2.2, tablet: 2.2, desktop: 1.55);

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            Text(
              'Seller Overview Dashboard',
              style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Real-time metrics, product performance, and order fulfillment summary.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.disabledColor),
            ),
            const SizedBox(height: 28),

            // Metrics Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: cardAspectRatio,
              children: [
                _buildMetricCard(
                  theme: theme,
                  title: 'Total Products',
                  value: '$totalProducts',
                  icon: Icons.inventory_2_outlined,
                  color: Colors.indigo,
                ),
                _buildMetricCard(
                  theme: theme,
                  title: 'Active Orders',
                  value: '$activeOrders',
                  icon: Icons.pending_actions_outlined,
                  color: Colors.amber,
                ),
                _buildMetricCard(
                  theme: theme,
                  title: 'Total Orders',
                  value: '$totalOrders',
                  icon: Icons.list_alt_outlined,
                  color: Colors.teal,
                ),
                _buildMetricCard(
                  theme: theme,
                  title: 'Total Revenue',
                  value: '\$${revenue.toStringAsFixed(2)}',
                  icon: Icons.monetization_on_outlined,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Analytics mock chart & Recent Orders split layout
            context.isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildSalesChart(theme),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 1,
                        child: _buildRecentOrders(context, appState, theme),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSalesChart(theme),
                      const SizedBox(height: 24),
                      _buildRecentOrders(context, appState, theme),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required ThemeData theme,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: theme.textTheme.headlineLarge?.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesChart(ThemeData theme) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales Performance (Mocked)',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Monthly revenue analytics based on completed COD fulfillments.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 32),
            // Custom drawn Bar Chart
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildChartBar('Jan', 40, theme),
                _buildChartBar('Feb', 60, theme),
                _buildChartBar('Mar', 50, theme),
                _buildChartBar('Apr', 80, theme),
                _buildChartBar('May', 95, theme),
                _buildChartBar('Jun', 120, theme),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartBar(String label, double height, ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 24,
          height: height,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.85),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentOrders(BuildContext context, AppState appState, ThemeData theme) {
    final recentOrders = appState.orders.take(3).toList();

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activity',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    appState.switchDashboardScreen(DashboardScreen.orders);
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const Divider(height: 12),
            const SizedBox(height: 12),
            if (recentOrders.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No orders recorded yet.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentOrders.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = recentOrders[index];
                  return Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: order.status.color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(order.status.icon, color: order.status.color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.id,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'by ${order.customerName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.grey, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '\$${order.total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
