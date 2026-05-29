import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/payment_provider.dart';
import '../../../models/checkout_models.dart';
import '../../../widgets/custom_button.dart';
import 'add_payment_method_page.dart';

class PaymentMethodsPage extends StatelessWidget {
  final bool isSelecting;

  const PaymentMethodsPage({super.key, this.isSelecting = false});

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(isSelecting ? 'Select Payment' : 'Payment Methods'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: StreamBuilder<List<PaymentMethodModel>>(
        stream: paymentProvider.getPaymentMethods(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState(context);
          }

          final methods = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: methods.length,
            itemBuilder: (context, index) {
              final method = methods[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildCardItem(context, method, paymentProvider, index == 0),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: CustomButton(
          text: 'Add New Card',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddPaymentMethodPage()),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.credit_card_off_outlined, size: 80, color: AppColors.grey.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            'No saved cards',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardItem(BuildContext context, PaymentMethodModel method, PaymentProvider provider, bool isDefault) {
    return InkWell(
      onTap: isSelecting ? () => Navigator.pop(context, method) : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDefault
                ? [AppColors.primaryLight, AppColors.primary]
                : [
                    Theme.of(context).colorScheme.surface,
                    Theme.of(context).colorScheme.surface,
                  ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDefault
                ? Colors.transparent
                : Theme.of(context).dividerColor.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  method.type == 'Visa' ? Icons.credit_card : Icons.payment,
                  color: isDefault ? Colors.white : AppColors.primary,
                  size: 32,
                ),
                if (isDefault) const Icon(Icons.check_circle, color: Colors.white),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              method.cardNumber,
              style: TextStyle(
                color: isDefault ? Colors.white : Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CARD HOLDER',
                      style: TextStyle(
                        color: isDefault
                            ? Colors.white.withValues(alpha: 0.6)
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      method.cardHolder,
                      style: TextStyle(
                        color: isDefault ? Colors.white : Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EXPIRES',
                      style: TextStyle(
                        color: isDefault
                            ? Colors.white.withValues(alpha: 0.6)
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      method.expiryDate,
                      style: TextStyle(
                        color: isDefault ? Colors.white : Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (!isSelecting) ...[
              Divider(
                height: 32,
                color: isDefault
                    ? Colors.white.withValues(alpha: 0.2)
                    : Theme.of(context).dividerColor.withValues(alpha: 0.1),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showDeleteConfirmation(context, provider, method.id),
                  child: Text(
                    'Delete Card',
                    style: TextStyle(
                      color: isDefault
                          ? Colors.white.withValues(alpha: 0.8)
                          : const Color(0xFFC05A5A),
                    ),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, PaymentProvider provider, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Card'),
        content: const Text('Are you sure you want to delete this payment method?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.deletePaymentMethod(id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
