import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';

class DatabaseSeeder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const Map<String, List<String>> _brandedNames = {
    'Bags': [
      'Celestial Tote',
      'Midnight Clutch',
      'Ethereal Satchel',
      'Luxe Hobo',
      'Urban Nomad',
      'Velvet Gala Pouch',
      'Sienna Crossbody',
      'Onyx Messenger',
      'Aurora Bucket Bag',
      'Seraphina Handbag'
    ],
    'Cosmetics': [
      'Radiant Glow Serum',
      'Velvet Matte Lipstick',
      'Hydra-Luxe Cream',
      'Celestial Eye Palette',
      'Midnight Repair',
      'Rose Quartz Blush',
      'Silk Finish Foundation',
      'Ocean Mist Toner',
      'Golden Hour Glow',
      'Pure Essence Cleanser'
    ],
    'Dresses': [
      'Midnight Elegance',
      'Azure Bloom Dress',
      'Scarlet Velvet Wrap',
      'Celestial Silk Maxi',
      'Ivory Grace Cocktail',
      'Emerald Forest Tea',
      'Sapphire Night Gown',
      'Pearl Satin Slip',
      'Onyx Chic LBD',
      'Golden Sun Boho'
    ],
    'Jewelry': [
      'Ethereal Diamonds',
      'Celestial Pearls',
      'Midnight Onyx Bangle',
      'Rose Gold Serenity',
      'Sapphire Dreams',
      'Emerald Isle Choker',
      'Silver Mist Hoops',
      'Amethyst Aura',
      'Golden Glow Anklet',
      'Crystal Light Cuffs'
    ],
    'Shoes': [
      'Urban Stride Sneaker',
      'Midnight Velvet Heel',
      'Celestial Leather Boot',
      'Azure Breeze Sandal',
      'Scarlet Rush Stiletto',
      'Onyx Shadow Loafer',
      'Pearl Grace Flat',
      'Emerald Peak Wedge',
      'Golden Sand Espadrille',
      'Silver Rain Ankle Boot'
    ],
  };

  static Future<void> seedData() async {
    try {
      log('Starting auto-seeding and update mechanism...', name: 'DatabaseSeeder');

      // 1. Seed Categories
      final List<Category> categories = [
        Category(id: 'bags', name: 'Bags', image: 'assets/images/Bags/11.jpg'),
        Category(id: 'cosmetics', name: 'Cosmetics', image: 'assets/images/cosmetics/41.jpg'),
        Category(id: 'dresses', name: 'Dresses', image: 'assets/images/Dresses/1.jpg'),
        Category(id: 'jewelry', name: 'Jewelry', image: 'assets/images/Jewelry/31.jpg'),
        Category(id: 'shoes', name: 'Shoes', image: 'assets/images/Shoes/21.jpg'),
      ];

      for (var category in categories) {
        await _firestore.collection('categories').doc(category.id).set(category.toMap());
      }

      // 2. Seed Products
      final Map<String, List<int>> productMapping = {
        'Bags': [11, 12, 13, 14, 15, 16, 17, 18, 19, 20],
        'Cosmetics': [41, 42, 43, 44, 45, 46, 47, 48, 49, 50],
        'Dresses': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
        'Jewelry': [31, 32, 33, 34, 35, 36, 37, 38, 39, 40],
        'Shoes': [21, 22, 23, 24, 25, 26, 27, 28, 29, 30],
      };

      for (var entry in productMapping.entries) {
        final categoryName = entry.key;
        final imageIds = entry.value;
        final names = _brandedNames[categoryName] ?? [];

        for (int i = 0; i < imageIds.length; i++) {
          final id = imageIds[i];
          final productId = 'prod_$id';
          final name = names.length > i ? names[i] : '$categoryName Style #$id';
          
          final imagePath = 'assets/images/$categoryName/$id.jpg'.replaceAll(
            'Cosmetics',
            'cosmetics',
          );

          final product = Product(
            id: productId,
            name: name,
            image: imagePath,
            price: 1500 + (id * 100).toDouble(),
            description: 'Experience the pinnacle of luxury with our $name. '
                'Crafted from premium materials, this $categoryName piece embodies the sophisticated '
                'essence of Azura Fashion.',
            category: categoryName,
          );

          await _firestore.collection('products').doc(productId).set(product.toMap());
        }
      }

      log('Auto-seeding and data update completed successfully!', name: 'DatabaseSeeder');
    } catch (e, stackTrace) {
      log('Error during seeding.', error: e, stackTrace: stackTrace, name: 'DatabaseSeeder');
    }
  }
}
