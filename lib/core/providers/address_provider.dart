import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/checkout_models.dart';

class AddressProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;

  // Fetch Addresses
  Stream<List<AddressModel>> getAddresses() {
    final currentUserId = userId;
    if (currentUserId == null) return Stream.value([]);

    return _firestore
        .collection('addresses')
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return AddressModel.fromMap({...doc.data(), 'id': doc.id});
          }).toList();
        });
  }

  // Add Address
  Future<void> addAddress(AddressModel address) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      await _firestore.collection('addresses').add({
        ...address.toMap(),
        'userId': currentUserId,
      });
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding address: $e');
    }
  }

  // Update Address
  Future<void> updateAddress(AddressModel address) async {
    final currentUserId = userId;
    if (currentUserId == null) return;

    try {
      await _firestore
          .collection('addresses')
          .doc(address.id)
          .update(address.toMap());
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating address: $e');
    }
  }

  // Delete Address
  Future<void> deleteAddress(String addressId) async {
    try {
      await _firestore.collection('addresses').doc(addressId).delete();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting address: $e');
    }
  }
}
