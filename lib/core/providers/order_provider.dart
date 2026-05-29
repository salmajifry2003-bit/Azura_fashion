import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;

  // Place Order
  Future<void> placeOrder(OrderModel order) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      await _firestore.collection('orders').doc(order.id).set(order.toMap());
      notifyListeners();
    } catch (e) {
      debugPrint('Error placing order: $e');
      rethrow;
    }
  }

  // Fetch Orders
  Stream<List<OrderModel>> getOrders() {
    final currentUserId = userId;
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          final orders = snapshot.docs.map((doc) {
            return OrderModel.fromMap(doc.data());
          }).toList();

          // Sort in-memory to avoid the requirement for a Firestore composite index
          orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return orders;
        });
  }

  // Update Order Status (e.g., Cancel)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus,
      });
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating order status: $e');
    }
  }
}
