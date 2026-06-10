import 'package:flutter/material.dart';
import 'package:ecommerce_web/features/cart/models/cart_item.dart';

enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get name {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return Colors.amber;
      case OrderStatus.processing:
        return Colors.orange;
      case OrderStatus.shipped:
        return Colors.indigo;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.pending:
        return Icons.hourglass_empty;
      case OrderStatus.processing:
        return Icons.sync_outlined;
      case OrderStatus.shipped:
        return Icons.local_shipping_outlined;
      case OrderStatus.delivered:
        return Icons.check_circle_outline;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }
}

class OrderModel {
  final String id;
  final List<CartItem> items;
  final double total;
  final String customerName;
  final String customerAddress;
  final String customerEmail;
  final String customerPhone;
  final OrderStatus status;
  final DateTime timestamp;

  const OrderModel({
    required this.id,
    required this.items,
    required this.total,
    required this.customerName,
    required this.customerAddress,
    required this.customerEmail,
    required this.customerPhone,
    required this.status,
    required this.timestamp,
  });

  OrderModel copyWith({
    String? id,
    List<CartItem>? items,
    double? total,
    String? customerName,
    String? customerAddress,
    String? customerEmail,
    String? customerPhone,
    OrderStatus? status,
    DateTime? timestamp,
  }) {
    return OrderModel(
      id: id ?? this.id,
      items: items ?? this.items,
      total: total ?? this.total,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
