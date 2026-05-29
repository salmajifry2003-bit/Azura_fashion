import 'product_model.dart';

class CartItem {
  final Product product;
  int quantity;
  String? size;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.size,
  });

  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'quantity': quantity,
      'size': size,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product.fromMap(map['product']),
      quantity: map['quantity'] ?? 1,
      size: map['size'],
    );
  }
}
