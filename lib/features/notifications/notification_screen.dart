import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../profile/pages/my_orders_page.dart';
import '../product/product_list_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Order Shipped!',
        'body': 'Your order #12345 has been shipped and is on its way.',
        'time': '2 hours ago',
        'icon': Icons.local_shipping_outlined,
        'route': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MyOrdersPage()),
            ),
      },
      {
        'title': 'Big Summer Sale!',
        'body': 'Get up to 50% off on all summer dresses. Shop now!',
        'time': '5 hours ago',
        'icon': Icons.campaign_outlined,
        'route': () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const ProductListScreen(initialCategory: 'Dresses')),
            ),
      },
      {
        'title': 'New Arrival',
        'body': 'Check out our new Rose Silk collection.',
        'time': '1 day ago',
        'icon': Icons.new_releases_outlined,
        'route': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProductListScreen()),
            ),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: notifications.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return InkWell(
                  onTap: item['route'] as void Function()?,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.softPink,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item['icon'] as IconData, color: AppColors.primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] as String,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['body'] as String,
                                style: const TextStyle(color: AppColors.grey, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item['time'] as String,
                                style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text('No notifications yet.'),
    );
  }
}
