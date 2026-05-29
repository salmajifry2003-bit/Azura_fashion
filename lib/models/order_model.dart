import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';
import 'checkout_models.dart';

class OrderModel {
  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime orderDate;
  final String status; // e.g., 'Processing', 'Shipped', 'Delivered'
  final String userId;
  final AddressModel? shippingAddress;
  final PaymentMethodModel? paymentMethod;

  OrderModel({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.orderDate,
    this.status = 'Processing',
    required this.userId,
    this.shippingAddress,
    this.paymentMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'orderDate': Timestamp.fromDate(orderDate),
      'status': status,
      'userId': userId,
      'shippingAddress': shippingAddress?.toMap(),
      'paymentMethod': paymentMethod?.toMap(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic date) {
      if (date is Timestamp) return date.toDate();
      if (date is String) return DateTime.parse(date);
      return DateTime.now();
    }

    return OrderModel(
      id: map['id'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => CartItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      orderDate: parseDate(map['orderDate']),
      status: map['status'] ?? 'Processing',
      userId: map['userId'] ?? '',
      shippingAddress: map['shippingAddress'] != null 
          ? AddressModel.fromMap(map['shippingAddress']) 
          : null,
      paymentMethod: map['paymentMethod'] != null 
          ? PaymentMethodModel.fromMap(map['paymentMethod']) 
          : null,
    );
  }
}
