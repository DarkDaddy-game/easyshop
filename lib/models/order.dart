import 'package:flutter/material.dart';
import '../models/product.dart';

enum OrderStatus { pending, shipping, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Chờ xử lý';
      case OrderStatus.shipping:
        return 'Đang giao';
      case OrderStatus.delivered:
        return 'Đã giao';
      case OrderStatus.cancelled:
        return 'Đã hủy';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return const Color(0xFFEF9B27);
      case OrderStatus.shipping:
        return const Color(0xFF244BCB);
      case OrderStatus.delivered:
        return const Color(0xFF16A36A);
      case OrderStatus.cancelled:
        return const Color(0xFFE34B4B);
    }
  }
}

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;
}

class ShopOrder {
  final String id;
  final String customer;
  final String customerUsername;
  final String phone;
  final String address;
  final String paymentMethod;
  final String productSummary;
  final double amount;
  final OrderStatus status;
  final DateTime createdAt;

  const ShopOrder({
    required this.id,
    required this.customer,
    required this.productSummary,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.customerUsername = '',
    this.phone = '0901 234 567',
    this.address = 'TP. Huế, Thừa Thiên Huế',
    this.paymentMethod = 'Thanh toán khi nhận hàng (COD)',
  });

  ShopOrder copyWith({OrderStatus? status}) {
    return ShopOrder(
      id: id,
      customer: customer,
      customerUsername: customerUsername,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      productSummary: productSummary,
      amount: amount,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
