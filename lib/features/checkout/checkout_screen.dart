import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/order_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../models/cart_item_model.dart';
import '../../models/checkout_models.dart';
import '../../models/order_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/price_text.dart';
import '../profile/pages/payment_methods_page.dart';
import '../profile/pages/shipping_addresses_page.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> items;

  const CheckoutScreen({super.key, required this.items});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isPlacingOrder = false;
  AddressModel? _selectedAddress;
  PaymentMethodModel? _selectedPaymentMethod;
  bool _isCod = false;

  double get subtotal {
    return widget.items.fold(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
  }

  double get shipping => 500;
  double get total => subtotal + shipping;

  Future<void> _selectAddress() async {
    final result = await Navigator.push<AddressModel>(
      context,
      MaterialPageRoute(
        builder: (context) => const ShippingAddressesPage(isSelecting: true),
      ),
    );
    if (result != null) {
      setState(() => _selectedAddress = result);
    }
  }

  Future<void> _selectPaymentMethod() async {
    final result = await Navigator.push<PaymentMethodModel>(
      context,
      MaterialPageRoute(
        builder: (context) => const PaymentMethodsPage(isSelecting: true),
      ),
    );
    if (result != null) {
      setState(() {
        _selectedPaymentMethod = result;
        _isCod = false;
      });
    }
  }

  Future<void> _placeOrder(LanguageProvider langProvider) async {
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a shipping address')),
      );
      return;
    }

    if (!_isCod && _selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a payment method or choose COD'),
        ),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final cartProvider = Provider.of<CartProvider>(context, listen: false);

      final orderId = 'AZ-${const Uuid().v4().substring(0, 8).toUpperCase()}';

      final order = OrderModel(
        id: orderId,
        items: widget.items,
        totalAmount: total,
        orderDate: DateTime.now(),
        userId: orderProvider.userId ?? '',
        shippingAddress: _selectedAddress,
        paymentMethod: _isCod
            ? PaymentMethodModel(
                id: 'cod',
                type: 'COD',
                cardNumber: 'Cash on Delivery',
                expiryDate: '',
                cardHolder: '',
              )
            : _selectedPaymentMethod,
      );

      await orderProvider.placeOrder(order);

      for (var item in widget.items) {
        await cartProvider.removeFromCart(item.product.id, size: item.size);
      }

      if (mounted) {
        _showSuccessDialog(context, langProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to place order: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(langProvider.translate('checkout')),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              langProvider.translate('my_addresses'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            _buildAddressCard(context),
            const SizedBox(height: 32),

            Text(
              langProvider.translate('orders'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            ...widget.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildOrderItem(context, item),
              ),
            ),
            const SizedBox(height: 32),

            Text(
              langProvider.translate('payment_methods'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            _buildPaymentOptions(context),
            const SizedBox(height: 40),

            _buildPriceRow(context, langProvider.translate('subtotal'), subtotal),
            _buildPriceRow(context, langProvider.translate('shipping'), shipping),
            const Divider(height: 32),
            _buildPriceRow(context, langProvider.translate('total'), total, isTotal: true),

            const SizedBox(height: 40),
            _isPlacingOrder
                ? const Center(child: CircularProgressIndicator())
                : CustomButton(
                    text: langProvider.translate('place_order'),
                    onPressed: () => _placeOrder(langProvider),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _selectedAddress != null
              ? AppColors.primary
              : Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: AppColors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: _selectedAddress == null
                ? const Text(
                    'Please select a shipping address',
                    style: TextStyle(color: AppColors.grey),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedAddress!.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${_selectedAddress!.address}, ${_selectedAddress!.city}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
          ),
          TextButton(
            onPressed: _selectAddress,
            child: Text(
              _selectedAddress == null ? 'Select' : 'Change',
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, CartItem item) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: item.product.image.startsWith('http')
              ? Image.network(
                  item.product.image,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                )
              : Image.asset(
                  item.product.image,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.product.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                'Qty: ${item.quantity}',
                style: const TextStyle(color: AppColors.grey, fontSize: 12),
              ),
              if (item.size != null)
                Text(
                  'Size: ${item.size}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 11),
                ),
            ],
          ),
        ),
        PriceText(price: item.product.price * item.quantity),
      ],
    );
  }

  Widget _buildPaymentOptions(BuildContext context) {
    return Column(
      children: [
        _buildOptionTile(
          context: context,
          icon: Icons.money,
          title: 'Cash on Delivery',
          isSelected: _isCod,
          onTap: () => setState(() => _isCod = true),
        ),
        const SizedBox(height: 12),
        _buildOptionTile(
          context: context,
          icon: Icons.credit_card,
          title: _selectedPaymentMethod != null
              ? _selectedPaymentMethod!.cardNumber
              : 'Pay with Card',
          isSelected: !_isCod,
          onTap: () {
            if (_selectedPaymentMethod == null) {
              _selectPaymentMethod();
            } else {
              setState(() => _isCod = false);
            }
          },
          trailing: _selectedPaymentMethod != null
              ? TextButton(
                  onPressed: _selectPaymentMethod,
                  child: const Text(
                    'Change',
                    style: TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                )
              : null,
        ),
      ],
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Theme.of(context).dividerColor.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.grey),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.grey,
                ),
              ),
            ),
            ...?(trailing != null ? [trailing] : null),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(BuildContext context, String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Theme.of(context).colorScheme.onSurface : AppColors.grey,
            ),
          ),
          PriceText(
            price: value,
            fontSize: isTotal ? 20 : 16,
            color: isTotal ? AppColors.primary : Theme.of(context).colorScheme.onSurface,
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, LanguageProvider langProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 80, color: AppColors.success),
            const SizedBox(height: 24),
            const Text(
              'Order Placed Successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your fashion items are on their way to you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Back to Home',
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
