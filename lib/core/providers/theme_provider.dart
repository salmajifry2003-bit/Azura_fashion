import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    // 1. Try to load from Local Storage (for fast initial load)
    final prefs = await SharedPreferences.getInstance();
    final localIsDark = prefs.getBool('is_dark_mode');
    
    if (localIsDark != null) {
      _themeMode = localIsDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }

    // 2. Sync from Firestore (if user is logged in)
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          if (data.containsKey('isDarkMode')) {
            final firestoreIsDark = data['isDarkMode'] as bool;
            if (firestoreIsDark != localIsDark) {
              _themeMode = firestoreIsDark ? ThemeMode.dark : ThemeMode.light;
              await prefs.setBool('is_dark_mode', firestoreIsDark);
              notifyListeners();
            }
          }
        }
      } catch (e) {
        debugPrint('Error syncing theme from Firestore: $e');
      }
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    
    // Save locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', isDark);
    
    // Save to Firestore
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).update({
          'isDarkMode': isDark,
        });
      } catch (e) {
        debugPrint('Error saving theme to Firestore: $e');
      }
    }
    
    notifyListeners();
  }

  Future<void> resetTheme() async {
    _themeMode = ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_dark_mode');
    notifyListeners();
  }
}
