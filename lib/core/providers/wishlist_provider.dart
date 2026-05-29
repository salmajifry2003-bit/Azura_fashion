import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/product_model.dart';

class WishlistProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Product> _items = [];

  WishlistProvider() {
    _listenToWishlist();
  }

  List<Product> get items => _items;
  String? get userId => _auth.currentUser?.uid;

  void _listenToWishlist() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _firestore
            .collection('users')
            .doc(user.uid)
            .collection('wishlist')
            .snapshots()
            .listen((snapshot) {
          _items = snapshot.docs.map((doc) => Product.fromMap(doc.data())).toList();
          notifyListeners();
        }, onError: (e) {
          debugPrint('Wishlist Stream Error: $e');
        });
      } else {
        _items = [];
        notifyListeners();
      }
    });
  }

  bool isWishlisted(Product product) {
    return _items.any((item) => item.id == product.id);
  }

  Future<void> toggleWishlist(Product product) async {
    final currentUserId = userId;
    if (currentUserId == null) {
      debugPrint('Error: User ID is null, cannot toggle wishlist');
      return;
    }

    final docRef = _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('wishlist')
        .doc(product.id);

    try {
      final doc = await docRef.get();
      if (doc.exists) {
        await docRef.delete();
      } else {
        await docRef.set(product.toMap());
      }
    } catch (e) {
      debugPrint('Error toggling wishlist: $e');
    }
  }
}
