import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/features/auth/models/user_role.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';
import 'package:ecommerce_web/features/dashboard/views/dashboard_overview_page.dart';
import 'package:ecommerce_web/features/dashboard/views/product_management_page.dart';
import 'package:ecommerce_web/features/dashboard/views/order_fulfillment_page.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final activeScreen = appState.activeDashboardScreen;

    // Switch views
    Widget bodyContent;
    switch (activeScreen) {
      case DashboardScreen.products:
        bodyContent = const ProductManagementPage();
        break;
      case DashboardScreen.orders:
        bodyContent = const OrderFulfillmentPage();
        break;
      case DashboardScreen.overview:
      default:
        bodyContent = const DashboardOverviewPage();
        break;
    }

    if (context.isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            // Left Sidebar
            _buildSidebar(context, appState, theme),
            const VerticalDivider(width: 1),
            // Main Content Area
            Expanded(child: bodyContent),
          ],
        ),
      );
    } else {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            activeScreen == DashboardScreen.products
                ? 'Product Inventory'
                : (activeScreen == DashboardScreen.orders ? 'Order Fulfillment' : 'Seller Admin'),
          ),
        ),
        drawer: _buildDrawer(context, appState, theme),
        body: bodyContent,
      );
    }
  }

  // --- Desktop Left Sidebar ---
  Widget _buildSidebar(BuildContext context, AppState appState, ThemeData theme) {
    return Container(
      width: 260,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar Header logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                Icon(Icons.dashboard_customize, color: theme.colorScheme.primary, size: 26),
                const SizedBox(width: 12),
                const Text(
                  'SELLER PANEL',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),

          // Sidebar Navigation lists
          _SidebarButton(
            title: 'Overview',
            icon: Icons.analytics_outlined,
            selectedIcon: Icons.analytics,
            isSelected: appState.activeDashboardScreen == DashboardScreen.overview,
            onTap: () => appState.switchDashboardScreen(DashboardScreen.overview),
          ),
          const SizedBox(height: 8),
          _SidebarButton(
            title: 'Product CRUD',
            icon: Icons.inventory_2_outlined,
            selectedIcon: Icons.inventory_2,
            isSelected: appState.activeDashboardScreen == DashboardScreen.products,
            onTap: () => appState.switchDashboardScreen(DashboardScreen.products),
          ),
          const SizedBox(height: 8),
          _SidebarButton(
            title: 'Order Fulfillment',
            icon: Icons.assignment_turned_in_outlined,
            selectedIcon: Icons.assignment_turned_in,
            isSelected: appState.activeDashboardScreen == DashboardScreen.orders,
            onTap: () => appState.switchDashboardScreen(DashboardScreen.orders),
          ),

          const Spacer(),
          // Back to Customer portal
          _SidebarButton(
            title: 'Customer Portal',
            icon: Icons.shopping_bag_outlined,
            selectedIcon: Icons.shopping_bag,
            isSelected: false,
            color: theme.colorScheme.secondary,
            onTap: () {
              appState.switchRole(UserRole.customer);
              appState.switchCustomerScreen(CustomerScreen.products);
            },
          ),
        ],
      ),
    );
  }

  // --- Mobile Drawer ---
  Widget _buildDrawer(BuildContext context, AppState appState, ThemeData theme) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.colorScheme.primary),
            child: Row(
              children: [
                const Icon(Icons.dashboard, color: Colors.white, size: 36),
                const SizedBox(width: 12),
                Text(
                  'SELLER PANEL',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.analytics),
            title: const Text('Overview'),
            selected: appState.activeDashboardScreen == DashboardScreen.overview,
            onTap: () {
              Navigator.pop(context);
              appState.switchDashboardScreen(DashboardScreen.overview);
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2),
            title: const Text('Product CRUD'),
            selected: appState.activeDashboardScreen == DashboardScreen.products,
            onTap: () {
              Navigator.pop(context);
              appState.switchDashboardScreen(DashboardScreen.products);
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment_turned_in),
            title: const Text('Order Fulfillment'),
            selected: appState.activeDashboardScreen == DashboardScreen.orders,
            onTap: () {
              Navigator.pop(context);
              appState.switchDashboardScreen(DashboardScreen.orders);
            },
          ),
          const Divider(),
          const Spacer(),
          ListTile(
            leading: Icon(Icons.shopping_bag, color: theme.colorScheme.secondary),
            title: Text('CUSTOMER SHOP', style: TextStyle(color: theme.colorScheme.onBackground, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              appState.switchRole(UserRole.customer);
              appState.switchCustomerScreen(CustomerScreen.products);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SidebarButton extends StatefulWidget {
  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _SidebarButton({
    required this.title,
    required this.icon,
    required this.selectedIcon,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  State<_SidebarButton> createState() => _SidebarButtonState();
}

class _SidebarButtonState extends State<_SidebarButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = widget.isSelected;
    final primaryColor = widget.color ?? theme.colorScheme.primary;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor.withOpacity(0.08)
                : (_isHovered ? Colors.grey[100] : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? primaryColor.withOpacity(0.3) : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? widget.selectedIcon : widget.icon,
                color: isSelected ? primaryColor : Colors.grey[600],
                size: 20,
              ),
              const SizedBox(width: 16),
              Text(
                widget.title,
                style: TextStyle(
                  color: isSelected ? primaryColor : Colors.grey[800],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
