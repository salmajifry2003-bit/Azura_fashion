import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/wishlist_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../widgets/product_card.dart';
import '../../product/product_detail_screen.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistItems = Provider.of<WishlistProvider>(context).items;
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(langProvider.translate('my_wishlist')),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: wishlistItems.isEmpty
          ? Center(
              child: Text(
                '${langProvider.translate('my_wishlist')} is empty.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: wishlistItems.length,
              itemBuilder: (context, index) {
                final product = wishlistItems[index];
                return ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
