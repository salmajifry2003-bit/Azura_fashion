import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get user => _authService.currentUser;

  // Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.login(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Unexpected error: ${e.toString()}';
      _setLoading(false);
      return false;
    }
  }

  // Google Login
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _error = null;
    try {
      final result = await _authService.signInWithGoogle();
      _setLoading(false);
      return result != null;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Unexpected error: ${e.toString()}';
      _setLoading(false);
      return false;
    }
  }

  // Sign up
  Future<bool> signUp(String email, String password, String fullName) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Unexpected error: ${e.toString()}';
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }

  // Update Profile Name
  Future<bool> updateProfile(String fullName) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.updateProfile(fullName);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Update Email
  Future<bool> updateEmail(String email) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.updateEmail(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Update Password
  Future<bool> updatePassword(String password) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.updatePassword(password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // Helper method to translate Firebase error codes
  String _getErrorMessage(String code) {
    debugPrint('Firebase Auth Error Code: $code'); // Debugging line
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'operation-not-allowed':
        return 'Email/Password login is not enabled in Firebase Console.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}
