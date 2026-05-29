import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Center'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'How can we help you?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Search for help...',
              prefixIcon: Icon(Icons.search),
              fillColor: AppColors.lightGrey,
            ),
          ),
          const SizedBox(height: 32),
          _buildFaqItem('How to track my order?'),
          _buildFaqItem('What is the return policy?'),
          _buildFaqItem('Can I change my shipping address?'),
          _buildFaqItem('How do I use a promo code?'),
          const SizedBox(height: 32),
          const Text('Contact Us', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.email_outlined, color: AppColors.primary),
            title: const Text('Email Support'),
            subtitle: const Text('support@azurafashion.com'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined, color: AppColors.primary),
            title: const Text('Call Us'),
            subtitle: const Text('+94 11 234 5678'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question) {
    return ExpansionTile(
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.w500)),
      children: const [
        Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
            style: TextStyle(color: AppColors.grey),
          ),
        ),
      ],
    );
  }
}
