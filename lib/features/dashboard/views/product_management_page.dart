import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/features/products/models/product.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';
import 'package:ecommerce_web/core/widgets/action_button.dart';
import 'package:ecommerce_web/core/widgets/custom_text_field.dart';

class ProductManagementPage extends StatefulWidget {
  const ProductManagementPage({super.key});

  @override
  State<ProductManagementPage> createState() => _ProductManagementPageState();
}

class _ProductManagementPageState extends State<ProductManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);

    final double padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 32.0);

    // Filtered products list
    final filteredProducts = appState.products.where((p) {
      return p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Product Inventory',
                        style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Total inventory count: ${appState.products.length} items',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.disabledColor),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showProductFormDialog(context, appState, theme),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Product'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Search Filter
            TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search products by title or category...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // Product List Grid/Table depending on Screen Width
            Expanded(
              child: filteredProducts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 48, color: theme.disabledColor),
                          const SizedBox(height: 12),
                          const Text('No products matching filter criteria.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : context.isDesktop
                      ? _buildDesktopDataTable(context, filteredProducts, appState, theme)
                      : _buildMobileProductList(context, filteredProducts, appState, theme),
            ),
          ],
        ),
      ),
    );
  }

  // --- Desktop Table Layout ---
  Widget _buildDesktopDataTable(
    BuildContext context,
    List<Product> products,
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
              DataColumn(label: Text('Image', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Title', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Price', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Stock', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: products.map((product) {
              return DataRow(
                cells: [
                  // Image
                  DataCell(
                    Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported_outlined, size: 18),
                      ),
                    ),
                  ),
                  // Title
                  DataCell(
                    Text(
                      product.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  // Category
                  DataCell(Text(product.category)),
                  // Price
                  DataCell(Text('\$${product.price.toStringAsFixed(2)}')),
                  // Stock
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: product.stock == 0
                            ? Colors.red.withOpacity(0.1)
                            : (product.stock <= 3 ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.1)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${product.stock}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: product.stock == 0
                              ? Colors.red
                              : (product.stock <= 3 ? Colors.orange : Colors.green),
                        ),
                      ),
                    ),
                  ),
                  // Actions CRUD
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                          onPressed: () => _showProductFormDialog(context, appState, theme, product: product),
                          tooltip: 'Edit Product',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                          onPressed: () => _showDeleteConfirmation(context, appState, product),
                          tooltip: 'Delete Product',
                        ),
                      ],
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
  Widget _buildMobileProductList(
    BuildContext context,
    List<Product> products,
    AppState appState,
    ThemeData theme,
  ) {
    return ListView.separated(
      itemCount: products.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported_outlined, size: 18),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Category: ${product.category} • Price: \$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'In Stock: ${product.stock}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: product.stock == 0
                              ? Colors.red
                              : (product.stock <= 3 ? Colors.orange : Colors.green),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                  onPressed: () => _showProductFormDialog(context, appState, theme, product: product),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                  onPressed: () => _showDeleteConfirmation(context, appState, product),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, AppState appState, Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text('Are you sure you want to delete "${product.title}"? This cannot be undone.'),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await appState.deleteProduct(product.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Product "${product.title}" deleted!')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showProductFormDialog(
    BuildContext context,
    AppState appState,
    ThemeData theme, {
    Product? product,
  }) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: product?.title ?? '');
    final priceController = TextEditingController(text: product != null ? '${product.price}' : '');
    final descriptionController = TextEditingController(text: product?.description ?? '');
    final categoryController = TextEditingController(text: product?.category ?? 'Electronics');
    final stockController = TextEditingController(text: product != null ? '${product.stock}' : '10');
    final imageUrlController = TextEditingController(text: product?.imageUrl ?? 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500');

    final isEdit = product != null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          scrollable: true,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isEdit ? 'Edit Product' : 'Add New Product'),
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
                  CustomTextField(
                    controller: titleController,
                    label: 'Product Title',
                    hintText: 'Enter product name...',
                    validator: (val) => val == null || val.trim().isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: priceController,
                          label: 'Price (\$)',
                          hintText: '49.99',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Required';
                            if (double.tryParse(val) == null) return 'Invalid price';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: stockController,
                          label: 'Stock Count',
                          hintText: '10',
                          keyboardType: TextInputType.number,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Required';
                            if (int.tryParse(val) == null) return 'Invalid stock';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: categoryController,
                    label: 'Category',
                    hintText: 'Electronics, Fashion, Home...',
                    validator: (val) => val == null || val.trim().isEmpty ? 'Category is required' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: imageUrlController,
                    label: 'Image URL',
                    hintText: 'https://example.com/photo.jpg',
                    validator: (val) => val == null || val.trim().isEmpty ? 'Image URL is required' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: descriptionController,
                    label: 'Description',
                    hintText: 'Enter complete product specifications...',
                    maxLines: 4,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Description is required' : null,
                  ),
                  const SizedBox(height: 16),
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
              width: 120,
              child: ActionButton(
                text: isEdit ? 'SAVE' : 'ADD',
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final newProduct = Product(
                      id: product?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim(),
                      price: double.parse(priceController.text.trim()),
                      imageUrl: imageUrlController.text.trim(),
                      category: categoryController.text.trim(),
                      stock: int.parse(stockController.text.trim()),
                    );

                    Navigator.pop(context); // Close product form dialog

                    if (isEdit) {
                      await appState.updateProduct(newProduct);
                    } else {
                      await appState.addProduct(newProduct);
                    }

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEdit
                                ? 'Product "${newProduct.title}" updated!'
                                : 'Product "${newProduct.title}" created successfully!',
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
