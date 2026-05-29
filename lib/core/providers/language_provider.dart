import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  String _selectedLanguage = 'English';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get selectedLanguage => _selectedLanguage;

  LanguageProvider() {
    _loadLanguageFromFirestore();
  }

  Future<void> _loadLanguageFromFirestore() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          if (data.containsKey('language')) {
            _selectedLanguage = data['language'] as String;
            notifyListeners();
          }
        }
      } catch (e) {
        debugPrint('Error loading language from Firestore: $e');
      }
    }
  }

  Future<void> setLanguage(String language) async {
    if (_selectedLanguage == language) return;
    
    _selectedLanguage = language;
    notifyListeners();

    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'language': language,
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Error saving language to Firestore: $e');
      }
    }
  }

  // Translation Helper
  String translate(String key) {
    return _translations[_selectedLanguage]?[key] ?? _translations['English']?[key] ?? key;
  }

  void resetLanguage() {
    _selectedLanguage = 'English';
    notifyListeners();
  }

  static final Map<String, Map<String, String>> _translations = {
    'English': {
      'settings': 'Settings',
      'app_settings': 'APP SETTINGS',
      'push_notifications': 'Push Notifications',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'support': 'SUPPORT',
      'privacy_policy': 'Privacy Policy',
      'terms_of_service': 'Terms of Service',
      'about_app': 'About App',
      'select_language': 'Select Language',
      'my_profile': 'My Profile',
      'account': 'ACCOUNT',
      'edit_profile': 'Edit Profile',
      'my_wishlist': 'My Wishlist',
      'my_reviews': 'My Reviews',
      'my_addresses': 'My Addresses',
      'payment_methods': 'Payment Methods',
      'orders': 'ORDERS',
      'order_history': 'Order History',
      'log_out': 'Log Out',
      'home': 'Home',
      'search': 'Search',
      'wishlist': 'Wishlist',
      'cart': 'Cart',
      'categories': 'Categories',
      'see_all': 'See All',
      'new_arrivals': 'New Arrivals',
      'best_selling': 'Best Selling',
      'add_to_cart': 'Add to Cart',
      'buy_now': 'Buy Now',
      'description': 'Description',
      'related_products': 'Related Products',
      'checkout': 'Checkout',
      'total': 'Total',
      'shipping': 'Shipping',
      'subtotal': 'Subtotal',
      'place_order': 'Place Order',
      'empty_cart': 'Your cart is empty',
      'continue_shopping': 'Continue Shopping',
      'email': 'Email Address',
      'password': 'Password',
      'full_name': 'Full Name',
      'log_in': 'Login',
      'reset_password': 'Reset Password',
    },
    'Sinhala': {
      'settings': 'සැකසුම්',
      'app_settings': 'යෙදුම් සැකසුම්',
      'push_notifications': 'දැනුම්දීම්',
      'dark_mode': 'අඳුරු ප්‍රකාරය',
      'language': 'භාෂාව',
      'support': 'සහාය',
      'privacy_policy': 'රහස්‍යතා ප්‍රතිපත්තිය',
      'terms_of_service': 'සේවා කොන්දේසි',
      'about_app': 'යෙදුම ගැන',
      'select_language': 'භාෂාව තෝරන්න',
      'my_profile': 'මගේ ගිණුම',
      'account': 'ගිණුම',
      'edit_profile': 'ගිණුම සංස්කරණය කරන්න',
      'my_wishlist': 'මගේ කැමැත්ත',
      'my_reviews': 'මගේ සමාලෝචන',
      'my_addresses': 'මගේ ලිපින',
      'payment_methods': 'ගෙවීම් ක්‍රම',
      'orders': 'ඇණවුම්',
      'order_history': 'ඇණවුම් ඉතිහාසය',
      'log_out': 'පිටවෙන්න',
      'home': 'මුල් පිටුව',
      'search': 'සොයන්න',
      'wishlist': 'ප්‍රියතම',
      'cart': 'කරත්තය',
      'categories': 'ප්‍රවර්ග',
      'see_all': 'සියල්ල බලන්න',
      'new_arrivals': 'අලුත්ම පැමිණීම්',
      'best_selling': 'වැඩිපුරම අලෙවි වන',
      'add_to_cart': 'කරත්තයට එක් කරන්න',
      'buy_now': 'දැන් මිලදී ගන්න',
      'description': 'විස්තරය',
      'related_products': 'අදාළ නිෂ්පාදන',
      'checkout': 'ගෙවීම්',
      'total': 'එකතුව',
      'shipping': 'නැව්ගත කිරීම',
      'subtotal': 'උප එකතුව',
      'place_order': 'ඇණවුම ලබා දෙන්න',
      'empty_cart': 'ඔබේ කරත්තය හිස් ය',
      'continue_shopping': 'දිගටම සාප්පු යන්න',
    },
    'Tamil': {
      'settings': 'அமைப்புகள்',
      'app_settings': 'பயன்பாட்டு அமைப்புகள்',
      'push_notifications': 'அறிவிப்புகள்',
      'dark_mode': 'இருண்ட பயன்முறை',
      'language': 'மொழி',
      'support': 'ஆதரவு',
      'privacy_policy': 'தனியுரிமைக் கொள்கை',
      'terms_of_service': 'சேவை விதிமுறைகள்',
      'about_app': 'பயன்பாடு பற்றி',
      'select_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
      'my_profile': 'எனது சுயவிவரம்',
      'account': 'கணக்கு',
      'edit_profile': 'சுயவிவரத்தைத் திருத்து',
      'my_wishlist': 'எனது விருப்பப்பட்டியல்',
      'my_reviews': 'எனது மதிப்புரைகள்',
      'my_addresses': 'எனது முகவரிகள்',
      'payment_methods': 'பணம் செலுத்தும் முறைகள்',
      'orders': 'கட்டளைகள்',
      'order_history': 'ஆர்டர் வரலாறு',
      'log_out': 'வெளியேறு',
      'home': 'முகப்பு',
      'search': 'தேடல்',
      'wishlist': 'விருப்பப்பட்டியல்',
      'cart': 'கூடை',
      'categories': 'வகைகள்',
      'see_all': 'அனைத்தையும் பார்',
      'new_arrivals': 'புதிய வருகை',
      'best_selling': 'சிறந்த விற்பனை',
      'add_to_cart': 'கூடையில் சேர்',
      'buy_now': 'இப்போது வாங்க',
      'description': 'விளக்கம்',
      'related_products': 'தொடர்புடைய தயாரிப்புகள்',
      'checkout': 'சரிபார்',
      'total': 'மொத்தம்',
      'shipping': 'கப்பல் போக்குவரத்து',
      'subtotal': 'துணைமொத்தம்',
      'place_order': 'ஆர்டர் செய்',
      'empty_cart': 'உங்கள் கூடை காலியாக உள்ளது',
      'continue_shopping': 'தொடர்ந்து ஷாப்பிங் செய்யுங்கள்',
    },
    'French': {
      'settings': 'Paramètres',
      'app_settings': 'PARAMÈTRES DE L\'APPLICATION',
      'push_notifications': 'Notifications push',
      'dark_mode': 'Mode sombre',
      'language': 'Langue',
      'support': 'SOUTIEN',
      'privacy_policy': 'Politique de confidentialité',
      'terms_of_service': 'Conditions d\'utilisation',
      'about_app': 'À propos de l\'application',
      'select_language': 'Choisir la langue',
      'my_profile': 'Mon profil',
      'account': 'COMPTE',
      'edit_profile': 'Modifier le profil',
      'my_wishlist': 'Ma liste de souhaits',
      'my_reviews': 'Mes avis',
      'my_addresses': 'Mes adresses',
      'payment_methods': 'Modes de paiement',
      'orders': 'COMMANDES',
      'order_history': 'Historique des commandes',
      'log_out': 'Se déconnecter',
      'home': 'Accueil',
      'search': 'Recherche',
      'wishlist': 'Favoris',
      'cart': 'Panier',
      'categories': 'Catégories',
      'see_all': 'Voir tout',
      'new_arrivals': 'Nouveautés',
      'best_selling': 'Meilleures ventes',
      'add_to_cart': 'Ajouter au panier',
      'buy_now': 'Acheter maintenant',
      'description': 'Description',
      'related_products': 'Produits connexes',
      'checkout': 'Paiement',
      'total': 'Total',
      'shipping': 'Livraison',
      'subtotal': 'Sous-total',
      'place_order': 'Passer la commande',
      'empty_cart': 'Votre panier est vide',
      'continue_shopping': 'Continuer vos achats',
    },
    'Spanish': {
      'settings': 'Ajustes',
      'app_settings': 'AJUSTES DE LA APLICACIÓN',
      'push_notifications': 'Notificaciones push',
      'dark_mode': 'Modo oscuro',
      'language': 'Idioma',
      'support': 'SOPORTE',
      'privacy_policy': 'Política de privacidad',
      'terms_of_service': 'Términos de servicio',
      'about_app': 'Acerca de la aplicación',
      'select_language': 'Seleccionar idioma',
      'my_profile': 'Mi perfil',
      'account': 'CUENTA',
      'edit_profile': 'Editar perfil',
      'my_wishlist': 'Mi lista de deseos',
      'my_reviews': 'Mis reseñas',
      'my_addresses': 'Mis direcciones',
      'payment_methods': 'Métodos de pago',
      'orders': 'PEDIDOS',
      'order_history': 'Historial de pedidos',
      'log_out': 'Cerrar sesión',
      'home': 'Inicio',
      'search': 'Buscar',
      'wishlist': 'Deseos',
      'cart': 'Carrito',
      'categories': 'Categorías',
      'see_all': 'Ver todo',
      'new_arrivals': 'Novedades',
      'best_selling': 'Más vendidos',
      'add_to_cart': 'Añadir al carrito',
      'buy_now': 'Comprar ahora',
      'description': 'Descripción',
      'related_products': 'Productos relacionados',
      'checkout': 'Pagar',
      'total': 'Total',
      'shipping': 'Envío',
      'subtotal': 'Subtotal',
      'place_order': 'Realizar pedido',
      'empty_cart': 'Tu carrito está vacío',
      'continue_shopping': 'Continuar comprando',
    },
  };
}
