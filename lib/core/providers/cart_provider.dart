import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<CartItem> _items = [];
  final bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;

  String? get userId => _auth.currentUser?.uid;

  // Add to Cart
  Future<void> addToCart(Product product, {String? size}) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      final docId = '${product.id}${size != null ? "_$size" : ""}';
      final cartRef = _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .doc(docId);

      final doc = await cartRef.get();

      if (doc.exists) {
        await cartRef.update({'quantity': FieldValue.increment(1)});
      } else {
        final cartItem = CartItem(product: product, quantity: 1, size: size);
        await cartRef.set(cartItem.toMap());
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding to cart: $e');
    }
  }

  // Fetch Cart Items
  Stream<List<CartItem>> getCartItems() {
    final currentUserId = userId;
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('cart')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return CartItem.fromMap(doc.data());
          }).toList();
        });
  }

  // Update Quantity
  Future<void> updateQuantity(String productId, int newQuantity, {String? size}) async {
    final currentUserId = userId;
    if (currentUserId == null || newQuantity < 1) return;

    try {
      final docId = '$productId${size != null ? "_$size" : ""}';
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .doc(docId)
          .update({'quantity': newQuantity});
    } catch (e) {
      debugPrint('Error updating quantity: $e');
    }
  }

  // Remove from Cart
  Future<void> removeFromCart(String productId, {String? size}) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      final docId = '$productId${size != null ? "_$size" : ""}';
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .doc(docId)
          .delete();
    } catch (e) {
      debugPrint('Error removing from cart: $e');
    }
  }

  // Get Total Amount
  double getTotalAmount(List<CartItem> items) {
    double total = 0.0;
    for (var item in items) {
      total += item.product.price * item.quantity;
    }
    return total;
  }
}
