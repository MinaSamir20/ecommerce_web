import 'package:flutter/material.dart';
import 'package:ecommerce_web/features/auth/models/user_role.dart';
import 'package:ecommerce_web/features/products/models/product.dart';
import 'package:ecommerce_web/features/cart/models/cart_item.dart';
import 'package:ecommerce_web/features/orders/models/order.dart';

enum CustomerScreen {
  products,
  detail,
  cart,
  profile,
}

enum DashboardScreen {
  overview,
  products,
  orders,
}

class AppState extends ChangeNotifier {
  // --- Navigation & Role States ---
  UserRole _currentRole = UserRole.customer;
  CustomerScreen _activeCustomerScreen = CustomerScreen.products;
  DashboardScreen _activeDashboardScreen = DashboardScreen.overview;
  Product? _selectedProduct;

  UserRole get currentRole => _currentRole;
  CustomerScreen get activeCustomerScreen => _activeCustomerScreen;
  DashboardScreen get activeDashboardScreen => _activeDashboardScreen;
  Product? get selectedProduct => _selectedProduct;

  // --- Loading Overlay State ---
  bool _isLoading = false;
  String? _loadingMessage;

  bool get isLoading => _isLoading;
  String? get loadingMessage => _loadingMessage;

  // --- Products Catalog State ---
  final List<Product> _products = [];
  List<Product> get products => List.unmodifiable(_products);

  // --- Cart State ---
  final List<CartItem> _cart = [];
  List<CartItem> get cart => List.unmodifiable(_cart);

  // --- Orders State ---
  final List<OrderModel> _orders = [];
  List<OrderModel> get orders => List.unmodifiable(_orders);

  // Active tracking order (defaults to the last order placed, if any)
  String? _activeTrackingOrderId;
  String? get activeTrackingOrderId => _activeTrackingOrderId;

  AppState() {
    _initMockData();
  }

  // --- Initialization of Premium Mock Data ---
  void _initMockData() {
    // 6 Initial Premium Products
    _products.addAll([
      const Product(
        id: 'p1',
        title: 'Chrono-Classic Smart Watch',
        description: 'Experience luxury and technology combined. Features heart rate monitoring, premium AMOLED display, 7-day battery life, and high-grade stainless steel casing.',
        price: 189.99,
        imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&auto=format&fit=crop&q=80',
        category: 'Electronics',
        stock: 15,
      ),
      const Product(
        id: 'p2',
        title: 'Acoustic-Flow Studio Headphones',
        description: 'Immerse yourself in high-fidelity audio. Engineered with hybrid active noise cancellation, deep bass response, memory foam earcups, and up to 40 hours of playtime.',
        price: 249.50,
        imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&auto=format&fit=crop&q=80',
        category: 'Electronics',
        stock: 8,
      ),
      const Product(
        id: 'p3',
        title: 'Nomad Canvas Backpack',
        description: 'Designed for the modern adventurer. Water-resistant waxed canvas, dedicated 15-inch laptop compartment, ergonomic padded straps, and multiple quick-access pockets.',
        price: 85.00,
        imageUrl: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500&auto=format&fit=crop&q=80',
        category: 'Fashion',
        stock: 20,
      ),
      const Product(
        id: 'p4',
        title: 'Ergo-Glide Wireless Mouse',
        description: 'Ultimate comfort and precision. Features an ergonomic thumb rest, silent click buttons, adjustable DPI (up to 4000), and dual Bluetooth/USB connectivity.',
        price: 45.99,
        imageUrl: 'https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=500&auto=format&fit=crop&q=80',
        category: 'Electronics',
        stock: 35,
      ),
      const Product(
        id: 'p5',
        title: 'Carbon-Core Mechanical Keyboard',
        description: 'Elevate your typing. Full layout with tactile brown mechanical switches, custom RGB backlighting, durable double-shot PBT keycaps, and a premium aluminum frame.',
        price: 129.99,
        imageUrl: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=500&auto=format&fit=crop&q=80',
        category: 'Electronics',
        stock: 12,
      ),
      const Product(
        id: 'p6',
        title: 'Hydro-Shield Thermal Bottle',
        description: 'Keep your drinks at the perfect temperature. Double-wall vacuum insulated stainless steel, keeping cold drinks cold for 24h and hot drinks hot for 12h. BPA-free.',
        price: 29.99,
        imageUrl: 'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=500&auto=format&fit=crop&q=80',
        category: 'Home',
        stock: 50,
      ),
    ]);

    // Initial Mock Orders
    _orders.addAll([
      OrderModel(
        id: 'ORD-9823',
        items: [
          CartItem(product: _products[2], quantity: 1), // Nomad Canvas Backpack
          CartItem(product: _products[5], quantity: 2), // Hydro-Shield Thermal Bottle
        ],
        total: 144.98,
        customerName: 'Alex Mercer',
        customerAddress: '742 Evergreen Terrace, Springfield',
        customerEmail: 'alex.mercer@example.com',
        customerPhone: '555-0199',
        status: OrderStatus.delivered,
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
      ),
      OrderModel(
        id: 'ORD-7741',
        items: [
          CartItem(product: _products[0], quantity: 1), // Chrono-Classic Smart Watch
        ],
        total: 189.99,
        customerName: 'Sarah Connor',
        customerAddress: '1204 Flayderman Dr, Los Angeles',
        customerEmail: 'sarah.connor@example.com',
        customerPhone: '555-0245',
        status: OrderStatus.processing,
        timestamp: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ]);
  }

  // --- Loading State Utility ---
  void _setLoading(bool loading, [String? message]) {
    _isLoading = loading;
    _loadingMessage = message;
    notifyListeners();
  }

  // --- Role & Navigation Control ---
  void switchRole(UserRole role) {
    _currentRole = role;
    notifyListeners();
  }

  void switchCustomerScreen(CustomerScreen screen, {Product? product}) {
    _activeCustomerScreen = screen;
    if (product != null) {
      _selectedProduct = product;
    }
    notifyListeners();
  }

  void switchDashboardScreen(DashboardScreen screen) {
    _activeDashboardScreen = screen;
    notifyListeners();
  }

  void selectTrackingOrder(String orderId) {
    _activeTrackingOrderId = orderId;
    _activeCustomerScreen = CustomerScreen.profile; // Profile houses order history & tracking
    notifyListeners();
  }

  // --- Product CRUD Operations (Seller View) ---
  Future<void> addProduct(Product product) async {
    _setLoading(true, 'Adding product...');
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate API call
    _products.insert(0, product);
    _setLoading(false);
  }

  Future<void> updateProduct(Product product) async {
    _setLoading(true, 'Saving changes...');
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate API call
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      // Update selected product reference if open in detail view
      if (_selectedProduct?.id == product.id) {
        _selectedProduct = product;
      }
      notifyListeners();
    }
    _setLoading(false);
  }

  Future<void> deleteProduct(String id) async {
    _setLoading(true, 'Deleting product...');
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate API call
    _products.removeWhere((p) => p.id == id);
    _cart.removeWhere((item) => item.product.id == id); // Also remove from cart
    if (_selectedProduct?.id == id) {
      _selectedProduct = null;
      _activeCustomerScreen = CustomerScreen.products;
    }
    _setLoading(false);
  }

  // --- Cart Operations ---
  void addToCart(Product product) {
    if (product.stock <= 0) return;
    
    final existingIndex = _cart.indexWhere((item) => item.product.id == product.id);
    if (existingIndex != -1) {
      final currentQty = _cart[existingIndex].quantity;
      if (currentQty < product.stock) {
        _cart[existingIndex] = _cart[existingIndex].copyWith(quantity: currentQty + 1);
      }
    } else {
      _cart.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _cart.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void updateCartQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      _cart.removeWhere((item) => item.product.id == productId);
      notifyListeners();
      return;
    }

    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      final product = _cart[index].product;
      if (quantity <= product.stock) {
        _cart[index] = _cart[index].copyWith(quantity: quantity);
        notifyListeners();
      }
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  double get cartSubtotal => _cart.fold(0, (sum, item) => sum + item.totalPrice);
  double get cartShipping => cartSubtotal > 150 ? 0.0 : 15.0; // Free shipping above $150
  double get cartTotal => cartSubtotal + cartShipping;
  int get cartItemCount => _cart.fold(0, (sum, item) => sum + item.quantity);

  // --- Order Operations ---
  Future<void> placeOrder({
    required String name,
    required String address,
    required String email,
    required String phone,
  }) async {
    if (_cart.isEmpty) return;

    _setLoading(true, 'Placing order...');
    await Future.delayed(const Duration(milliseconds: 1000)); // Simulate checkout delays

    final orderId = 'ORD-${1000 + _orders.length + 1}';
    final newOrder = OrderModel(
      id: orderId,
      items: List.from(_cart),
      total: cartTotal,
      customerName: name,
      customerAddress: address,
      customerEmail: email,
      customerPhone: phone,
      status: OrderStatus.pending,
      timestamp: DateTime.now(),
    );

    // Deduct stock levels in-memory
    for (var cartItem in _cart) {
      final index = _products.indexWhere((p) => p.id == cartItem.product.id);
      if (index != -1) {
        final currentStock = _products[index].stock;
        _products[index] = _products[index].copyWith(
          stock: (currentStock - cartItem.quantity).clamp(0, 999999),
        );
      }
    }

    _orders.insert(0, newOrder);
    _activeTrackingOrderId = orderId; // Auto-track latest order
    _cart.clear();
    _activeCustomerScreen = CustomerScreen.profile; // Switch to profile to see order track

    _setLoading(false);
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    _setLoading(true, 'Updating order status...');
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate API latency
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: status);
      notifyListeners();
    }
    _setLoading(false);
  }

  // --- Statistics/Analytics (Seller Dashboard) ---
  int get totalProductsCount => _products.length;
  int get activeOrdersCount => _orders.where((o) => o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled).length;
  int get totalOrdersCount => _orders.length;
  double get totalRevenue => _orders
      .where((o) => o.status == OrderStatus.delivered)
      .fold(0.0, (sum, o) => sum + o.total);
}
