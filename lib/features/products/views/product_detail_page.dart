import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';
import 'package:ecommerce_web/core/widgets/action_button.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final product = appState.selectedProduct;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product Detail')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No product selected.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => appState.switchCustomerScreen(CustomerScreen.products),
                child: const Text('Back to Products'),
              ),
            ],
          ),
        ),
      );
    }

    final hasStock = product.stock > 0;
    final isLowStock = hasStock && product.stock <= 3;
    final padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 40.0);

    // Dynamic layout switcher: Columns on desktop, ListView on mobile
    Widget content = context.isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column: Image Box
              Expanded(
                flex: 1,
                child: _buildImageSection(context, product, theme),
              ),
              const SizedBox(width: 40),
              // Right Column: Details Box
              Expanded(
                flex: 1,
                child: _buildDetailsSection(context, product, theme, appState, hasStock, isLowStock),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageSection(context, product, theme),
              const SizedBox(height: 24),
              _buildDetailsSection(context, product, theme, appState, hasStock, isLowStock),
            ],
          );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => appState.switchCustomerScreen(CustomerScreen.products),
        ),
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
        child: content,
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, product, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: context.isDesktop ? 1.0 : 1.2,
        child: Image.network(
          product.imageUrl,
          fit: product.imageUrl.startsWith('http') ? BoxFit.cover : null,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                size: 96,
                color: theme.disabledColor.withOpacity(0.5),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailsSection(
    BuildContext context,
    product,
    ThemeData theme,
    AppState appState,
    bool hasStock,
    bool isLowStock,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Tag
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            product.category.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Title
        Text(
          product.title,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 12),
        // Reviews and Rating Mockup
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const Icon(Icons.star_half, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Text(
              '4.5',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            const Text('•'),
            const SizedBox(width: 8),
            Text(
              '38 reviews (Mocked)',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.disabledColor,
              ),
            ),
          ],
        ),
        const Divider(height: 32),
        // Price
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        // Stock status
        Row(
          children: [
            Icon(
              hasStock ? Icons.check_circle : Icons.remove_circle,
              color: hasStock ? Colors.green : Colors.red,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              hasStock
                  ? (isLowStock
                      ? 'In stock (Only ${product.stock} left!)'
                      : 'In stock (${product.stock} units available)')
                  : 'Out of Stock',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: hasStock ? (isLowStock ? Colors.orange : Colors.green) : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Description
        Text(
          product.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onBackground.withOpacity(0.8),
            height: 1.6,
          ),
        ),
        const Divider(height: 32),
        // Quantity / Add to Cart Action
        ActionButton(
          text: hasStock ? 'ADD TO CART' : 'OUT OF STOCK',
          icon: Icons.shopping_cart,
          onPressed: hasStock
              ? () {
                  appState.addToCart(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.title} added to cart!'),
                      duration: const Duration(seconds: 1),
                      action: SnackBarAction(
                        label: 'View Cart',
                        textColor: theme.colorScheme.secondary,
                        onPressed: () {
                          appState.switchCustomerScreen(CustomerScreen.cart);
                        },
                      ),
                    ),
                  );
                }
              : null,
        ),
        const SizedBox(height: 24),
        // Trust Badges Grid
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              _buildTrustRow(Icons.payments_outlined, 'Cash on Delivery',
                  'Pay in cash when your order arrives. Safe and simple.'),
              const Divider(height: 20, thickness: 0.5),
              _buildTrustRow(Icons.restart_alt, 'Easy manual exchanges',
                  'Contact support for a seamless returns and replacements policy.'),
              const Divider(height: 20, thickness: 0.5),
              _buildTrustRow(Icons.support_agent, '24/7 Order Support',
                  'Need assistance? Our support agents resolve manual orders quickly.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrustRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: Colors.indigo),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
