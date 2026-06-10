import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';
import 'package:ecommerce_web/core/widgets/action_button.dart';
import 'package:ecommerce_web/core/widgets/custom_text_field.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final cartItems = appState.cart;

    final double padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 32.0);

    if (cartItems.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 80,
                  color: theme.disabledColor.withOpacity(0.5),
                ),
                const SizedBox(height: 24),
                Text(
                  'Your shopping cart is empty',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore our collections and add products to get started.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.disabledColor,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 200,
                  child: ActionButton(
                    text: 'Start Shopping',
                    onPressed: () {
                      appState.switchCustomerScreen(CustomerScreen.products);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget content = context.isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Items list
              Expanded(
                flex: 2,
                child: _buildItemsList(context, cartItems, appState, theme),
              ),
              const SizedBox(width: 32),
              // Right: Summary Panel
              Expanded(
                flex: 1,
                child: _buildSummaryPanel(context, appState, theme),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildItemsList(context, cartItems, appState, theme),
              const SizedBox(height: 24),
              _buildSummaryPanel(context, appState, theme),
            ],
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: [
          TextButton.icon(
            onPressed: () => appState.clearCart(),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Clear Cart'),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: content,
      ),
    );
  }

  Widget _buildItemsList(BuildContext context, cartItems, AppState appState, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shopping Cart (${appState.cartItemCount} items)',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cartItems.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final item = cartItems[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Image thumbnail
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        item.product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.image_not_supported_outlined,
                            color: theme.disabledColor.withOpacity(0.5),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Item details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.product.category,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\$${item.product.price.toStringAsFixed(2)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Quantity adjustments & delete
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Delete Button
                        IconButton(
                          onPressed: () => appState.removeFromCart(item.product),
                          icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Quantity controller
                        Row(
                          children: [
                            _QuantityButton(
                              icon: Icons.remove,
                              onPressed: () {
                                appState.updateCartQuantity(item.product.id, item.quantity - 1);
                              },
                            ),
                            Container(
                              alignment: Alignment.center,
                              width: 36,
                              child: Text(
                                '${item.quantity}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            _QuantityButton(
                              icon: Icons.add,
                              onPressed: () {
                                appState.updateCartQuantity(item.product.id, item.quantity + 1);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummaryPanel(BuildContext context, AppState appState, ThemeData theme) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            // Items subtotal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal'),
                Text('\$${appState.cartSubtotal.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 12),
            // Shipping
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Shipping Cost'),
                Text(
                  appState.cartShipping == 0
                      ? 'FREE'
                      : '\$${appState.cartShipping.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: appState.cartShipping == 0 ? Colors.green : null,
                    fontWeight: appState.cartShipping == 0 ? FontWeight.bold : null,
                  ),
                ),
              ],
            ),
            if (appState.cartShipping > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Add \$${(150.0 - appState.cartSubtotal).toStringAsFixed(2)} more for FREE shipping!',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const Divider(height: 32),
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${appState.cartTotal.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Checkout button
            ActionButton(
              text: 'PROCEED TO CHECKOUT',
              icon: Icons.shopping_bag,
              onPressed: () {
                _showCheckoutDialog(context, appState, theme);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, AppState appState, ThemeData theme) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          scrollable: true,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Checkout details'),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          content: Container(
            width: 500,
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: theme.colorScheme.secondary.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.payment, color: theme.colorScheme.secondary),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Manual Processing / Cash on Delivery. No online payment details required.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: nameController,
                    label: 'Full Name',
                    hintText: 'John Doe',
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: emailController,
                    label: 'Email Address',
                    hintText: 'john.doe@example.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: phoneController,
                    label: 'Phone Number',
                    hintText: '555-0199',
                    keyboardType: TextInputType.phone,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Phone number is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: addressController,
                    label: 'Shipping Address',
                    hintText: '123 Main St, Apt 4B, New York, NY',
                    maxLines: 3,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Shipping address is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 150,
              child: ActionButton(
                text: 'PLACE ORDER',
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(context); // Close checkout dialog
                    await appState.placeOrder(
                      name: nameController.text,
                      address: addressController.text,
                      email: emailController.text,
                      phone: phoneController.text,
                    );
                    // Scaffold successful order feedback
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Order placed successfully! Tracking ID: ${appState.activeTrackingOrderId}',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _QuantityButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 16,
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }
}
