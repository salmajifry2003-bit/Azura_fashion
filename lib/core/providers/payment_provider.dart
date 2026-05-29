import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/checkout_models.dart';

class PaymentProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;

  // Fetch Payment Methods
  Stream<List<PaymentMethodModel>> getPaymentMethods() {
    final currentUserId = userId;
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('payment_methods')
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return PaymentMethodModel.fromMap({...doc.data(), 'id': doc.id});
          }).toList();
        });
  }

  // Add Payment Method
  Future<void> addPaymentMethod(PaymentMethodModel method) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      await _firestore.collection('payment_methods').add({
        ...method.toMap(),
        'userId': currentUserId,
      });
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding payment method: $e');
    }
  }

  // Delete Payment Method
  Future<void> deletePaymentMethod(String methodId) async {
    try {
      await _firestore.collection('payment_methods').doc(methodId).delete();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting payment method: $e');
    }
  }
}
