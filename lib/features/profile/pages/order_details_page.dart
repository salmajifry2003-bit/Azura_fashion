import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/order_provider.dart';
import '../../../core/providers/review_provider.dart';
import '../../../models/order_model.dart';
import '../../../models/review_model.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/price_text.dart';

class OrderDetailsPage extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(order.orderDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Status & ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Placed on $dateStr',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      color: _getStatusColor(order.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 40),

            // Products List
            const Text(
              'Items',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.items.length,
              itemBuilder: (context, index) {
                final item = order.items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          item.product.image,
                          width: 70,
                          height: 70,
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Qty: ${item.quantity}',
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 13,
                              ),
                            ),
                            PriceText(price: item.product.price),
                          ],
                        ),
                      ),
                      if (order.status == 'Delivered')
                        TextButton(
                          onPressed: () {
                            _showReviewDialog(context, item.product, reviewProvider);
                          },
                          child: const Text(
                            'Add Review',
                            style: TextStyle(
                              color: Color(0xFF7A7091),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const Divider(height: 40),

            // Shipping Address
            if (order.shippingAddress != null) ...[
              const Text(
                'Shipping Address',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                order.shippingAddress!.name,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                '${order.shippingAddress!.address}, ${order.shippingAddress!.city}',
                style: const TextStyle(color: AppColors.grey),
              ),
              Text(
                order.shippingAddress!.phoneNumber,
                style: const TextStyle(color: AppColors.grey),
              ),
              const Divider(height: 40),
            ],

            // Payment Method
            if (order.paymentMethod != null) ...[
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.credit_card,
                    size: 20,
                    color: Color(0xFF7A7091),
                  ),
                  const SizedBox(width: 8),
                  Text(order.paymentMethod!.cardNumber),
                ],
              ),
              const Divider(height: 40),
            ],

            // Order Summary
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildPriceRow('Subtotal', order.totalAmount - 500),
            _buildPriceRow('Shipping Fee', 500),
            const Divider(height: 24),
            _buildPriceRow('Total Amount', order.totalAmount, isTotal: true),

            const SizedBox(height: 40),

            // Action Buttons
            if (order.status == 'Processing')
              CustomButton(
                text: 'Cancel Order',
                onPressed: () =>
                    _showCancelConfirmation(context, orderProvider),
                color: const Color(0xFFC05A5A),
                textColor: AppColors.white,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.black : AppColors.grey,
            ),
          ),
          PriceText(
            price: value,
            fontSize: isTotal ? 18 : 16,
            color: isTotal ? const Color(0xFF7A7091) : AppColors.black,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Processing':
        return const Color(0xFFFFAB2D);
      case 'Shipped':
        return const Color(0xFF2D8EFF);
      case 'Delivered':
        return const Color(0xFF2DFF8E);
      case 'Cancelled':
        return const Color(0xFFFF2D2D);
      default:
        return AppColors.grey;
    }
  }

  void _showCancelConfirmation(BuildContext context, OrderProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.updateOrderStatus(order.id, 'Cancelled');
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showReviewDialog(BuildContext context, dynamic product, ReviewProvider provider) {
    double selectedRating = 5;
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Review ${product.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Rate this product:'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    icon: Icon(
                      index < selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => setState(() => selectedRating = index + 1.0),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  hintText: 'Write your experience...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                if (user == null) return;

                final review = ReviewModel(
                  id: '',
                  userId: user.uid,
                  productId: product.id,
                  productName: product.name,
                  productImage: product.image,
                  reviewText: textController.text,
                  rating: selectedRating,
                  timestamp: DateTime.now(),
                );

                try {
                  await provider.addReview(review);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Review submitted successfully!'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
