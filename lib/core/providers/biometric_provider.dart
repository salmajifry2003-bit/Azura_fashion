import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BiometricProvider extends ChangeNotifier {
  final LocalAuthentication _auth = LocalAuthentication();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  
  bool _isBiometricEnabled = false;
  bool _isDeviceSupported = false;

  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isDeviceSupported => _isDeviceSupported;

  BiometricProvider() {
    _loadSettings();
    _checkDeviceSupport();
  }

  Future<void> _loadSettings() async {
    // 1. Load from local prefs
    final prefs = await SharedPreferences.getInstance();
    _isBiometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    notifyListeners();

    // 2. Sync from Firestore
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          if (data.containsKey('isBiometricEnabled')) {
            final firestoreEnabled = data['isBiometricEnabled'] as bool;
            if (firestoreEnabled != _isBiometricEnabled) {
              _isBiometricEnabled = firestoreEnabled;
              await prefs.setBool('biometric_enabled', firestoreEnabled);
              notifyListeners();
            }
          }
        }
      } catch (e) {
        debugPrint('Error syncing biometrics from Firestore: $e');
      }
    }
  }

  Future<void> _checkDeviceSupport() async {
    _isDeviceSupported = await _auth.isDeviceSupported() || await _auth.canCheckBiometrics;
    notifyListeners();
  }

  Future<bool> setBiometricEnabled(bool enabled) async {
    if (enabled) {
      final success = await authenticate();
      if (!success && !kIsWeb) return false; 
    }

    _isBiometricEnabled = enabled;
    
    // Local save
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', enabled);

    // Firestore save
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).update({
          'isBiometricEnabled': enabled,
        });
      } catch (e) {
        debugPrint('Error saving biometrics to Firestore: $e');
      }
    }

    notifyListeners();
    return true;
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Please authenticate to secure your account',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      debugPrint('Biometric authentication error: $e');
      return false;
    }
  }

  Future<void> resetSettings() async {
    _isBiometricEnabled = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('biometric_enabled');
    notifyListeners();
  }
}
