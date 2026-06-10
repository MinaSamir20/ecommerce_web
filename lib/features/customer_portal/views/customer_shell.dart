import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/features/auth/models/user_role.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';
import 'package:ecommerce_web/features/products/views/product_list_page.dart';
import 'package:ecommerce_web/features/products/views/product_detail_page.dart';
import 'package:ecommerce_web/features/cart/views/cart_page.dart';
import 'package:ecommerce_web/features/orders/views/order_history_page.dart';
import 'package:ecommerce_web/core/widgets/action_button.dart';

class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final activeScreen = appState.activeCustomerScreen;

    // Determine content page
    Widget pageBody;
    switch (activeScreen) {
      case CustomerScreen.detail:
        pageBody = const ProductDetailPage();
        break;
      case CustomerScreen.cart:
        pageBody = const CartPage();
        break;
      case CustomerScreen.profile:
        pageBody = const OrderHistoryPage();
        break;
      case CustomerScreen.products:
      default:
        pageBody = const ProductListPage();
        break;
    }

    return Scaffold(
      appBar: context.isDesktop
          ? _buildDesktopAppBar(context, appState, theme)
          : _buildMobileAppBar(context, appState, theme),
      drawer: context.isDesktop ? null : _buildMobileDrawer(context, appState, theme),
      body: pageBody,
      bottomNavigationBar: context.isDesktop ? null : _buildMobileBottomBar(context, appState, theme),
    );
  }

  // --- Desktop Navigation Header ---
  PreferredSizeWidget _buildDesktopAppBar(BuildContext context, AppState appState, ThemeData theme) {
    return AppBar(
      titleSpacing: 32,
      toolbarHeight: 72,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Icon(Icons.shopping_bag, color: theme.colorScheme.primary, size: 28),
          const SizedBox(width: 8),
          Text(
            'INDIGO MARKET',
            style: theme.textTheme.headlineLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
      actions: [
        // Navigation links
        _NavbarLink(
          label: 'Shop Catalog',
          icon: Icons.grid_view_outlined,
          isActive: appState.activeCustomerScreen == CustomerScreen.products ||
              appState.activeCustomerScreen == CustomerScreen.detail,
          onTap: () => appState.switchCustomerScreen(CustomerScreen.products),
        ),
        const SizedBox(width: 16),
        _NavbarLink(
          label: 'Shopping Cart',
          icon: Icons.shopping_cart_outlined,
          badgeCount: appState.cartItemCount,
          isActive: appState.activeCustomerScreen == CustomerScreen.cart,
          onTap: () => appState.switchCustomerScreen(CustomerScreen.cart),
        ),
        const SizedBox(width: 16),
        _NavbarLink(
          label: 'My Orders',
          icon: Icons.person_outline,
          isActive: appState.activeCustomerScreen == CustomerScreen.profile,
          onTap: () => appState.switchCustomerScreen(CustomerScreen.profile),
        ),
        const SizedBox(width: 24),
        // Switch user role button
        Padding(
          padding: const EdgeInsets.only(right: 32.0),
          child: ElevatedButton.icon(
            onPressed: () {
              appState.switchRole(UserRole.seller);
              appState.switchDashboardScreen(DashboardScreen.overview);
            },
            icon: const Icon(Icons.dashboard_customize_outlined, size: 16),
            label: const Text('SELLER DASHBOARD'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              minimumSize: const Size(0, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }

  // --- Mobile Navigation Header ---
  PreferredSizeWidget _buildMobileAppBar(BuildContext context, AppState appState, ThemeData theme) {
    return AppBar(
      title: Row(
        children: [
          Icon(Icons.shopping_bag, color: theme.colorScheme.primary, size: 24),
          const SizedBox(width: 8),
          Text(
            'INDIGO',
            style: theme.textTheme.headlineLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Badge.count(
            count: appState.cartItemCount,
            backgroundColor: theme.colorScheme.secondary,
            isLabelVisible: appState.cartItemCount > 0,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () => appState.switchCustomerScreen(CustomerScreen.cart),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  // --- Mobile Drawer Menu ---
  Widget _buildMobileDrawer(BuildContext context, AppState appState, ThemeData theme) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.colorScheme.primary),
            child: Row(
              children: [
                const Icon(Icons.shopping_bag, color: Colors.white, size: 36),
                const SizedBox(width: 12),
                Text(
                  'INDIGO MARKET',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.storefront),
            title: const Text('Customer Catalog'),
            selected: appState.activeCustomerScreen == CustomerScreen.products,
            onTap: () {
              Navigator.pop(context);
              appState.switchCustomerScreen(CustomerScreen.products);
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('My Cart'),
            selected: appState.activeCustomerScreen == CustomerScreen.cart,
            onTap: () {
              Navigator.pop(context);
              appState.switchCustomerScreen(CustomerScreen.cart);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Order History'),
            selected: appState.activeCustomerScreen == CustomerScreen.profile,
            onTap: () {
              Navigator.pop(context);
              appState.switchCustomerScreen(CustomerScreen.profile);
            },
          ),
          const Divider(),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ActionButton(
              text: 'SELLER DASHBOARD',
              icon: Icons.dashboard_customize,
              color: theme.colorScheme.secondary,
              onPressed: () {
                Navigator.pop(context);
                appState.switchRole(UserRole.seller);
                appState.switchDashboardScreen(DashboardScreen.overview);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // --- Mobile Bottom Navigation Bar ---
  Widget _buildMobileBottomBar(BuildContext context, AppState appState, ThemeData theme) {
    int currentIndex = 0;
    if (appState.activeCustomerScreen == CustomerScreen.cart) {
      currentIndex = 1;
    } else if (appState.activeCustomerScreen == CustomerScreen.profile) {
      currentIndex = 2;
    }

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) {
        if (index == 0) {
          appState.switchCustomerScreen(CustomerScreen.products);
        } else if (index == 1) {
          appState.switchCustomerScreen(CustomerScreen.cart);
        } else {
          appState.switchCustomerScreen(CustomerScreen.profile);
        }
      },
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_outlined),
          activeIcon: Icon(Icons.grid_view),
          label: 'Catalog',
        ),
        BottomNavigationBarItem(
          icon: Badge.count(
            count: appState.cartItemCount,
            backgroundColor: theme.colorScheme.secondary,
            isLabelVisible: appState.cartItemCount > 0,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          activeIcon: const Icon(Icons.shopping_cart),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Account',
        ),
      ],
    );
  }
}

class _NavbarLink extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavbarLink({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  State<_NavbarLink> createState() => _NavbarLinkState();
}

class _NavbarLinkState extends State<_NavbarLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlightColor = widget.isActive ? theme.colorScheme.primary : Colors.grey[700];

    Widget labelWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, size: 20, color: highlightColor),
        const SizedBox(width: 8),
        Text(
          widget.label,
          style: TextStyle(
            color: highlightColor,
            fontWeight: widget.isActive ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _isHovered ? theme.colorScheme.primary.withOpacity(0.04) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: widget.badgeCount > 0
              ? Badge.count(
                  count: widget.badgeCount,
                  backgroundColor: theme.colorScheme.secondary,
                  textColor: theme.colorScheme.onSecondary,
                  child: labelWidget,
                )
              : labelWidget,
        ),
      ),
    );
  }
}
