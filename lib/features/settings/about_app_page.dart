import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: const Text('About App'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ── Brand Header ────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Azura Fashion',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Version 1.0.0',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your premium fashion destination',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── About Description ────────────────────────────────────────────
            const _InfoCard(
              children: [
                _AboutSection(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Our Story',
                  body:
                      'Azura Fashion was founded with a singular vision — to bring premium, curated fashion directly to your fingertips. We believe every person deserves to feel confident and stylish without compromise.',
                ),
                _Divider(),
                _AboutSection(
                  icon: Icons.local_shipping_outlined,
                  title: 'Fast Delivery',
                  body:
                      'We deliver to every corner of Sri Lanka. Orders placed before 12 PM are dispatched the same day, with next-day delivery available in Colombo.',
                ),
                _Divider(),
                _AboutSection(
                  icon: Icons.verified_outlined,
                  title: 'Quality Guaranteed',
                  body:
                      'Every product on Azura Fashion is handpicked and quality-checked. We stand behind every item with a 7-day hassle-free return policy.',
                ),
                _Divider(),
                _AboutSection(
                  icon: Icons.security_outlined,
                  title: 'Secure Shopping',
                  body:
                      'Your data is protected with bank-grade encryption. We support multiple secure payment methods including cards, and Cash on Delivery.',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Tech & Contact Info ──────────────────────────────────────────
            const _InfoCard(
              children: [
                _InfoRow(
                  icon: Icons.code_outlined,
                  label: 'Built with',
                  value: 'Flutter + Firebase',
                ),
                _Divider(),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: 'hello@azurafashion.com',
                ),
                _Divider(),
                _InfoRow(
                  icon: Icons.language_outlined,
                  label: 'Website',
                  value: 'www.azurafashion.com',
                ),
                _Divider(),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  value: 'Colombo, Sri Lanka',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Social Links ─────────────────────────────────────────────────
            const _InfoCard(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Follow Us',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Row(
                    children: [
                      _SocialChip(label: 'Instagram', color: Color(0xFFE1306C)),
                      SizedBox(width: 10),
                      _SocialChip(label: 'Facebook', color: Color(0xFF1877F2)),
                      SizedBox(width: 10),
                      _SocialChip(label: 'TikTok', color: Color(0xFF010101)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Copyright ────────────────────────────────────────────────────
            const Text(
              '© 2025 Azura Fashion. All rights reserved.',
              style: TextStyle(fontSize: 12, color: AppColors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared components
// ─────────────────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _AboutSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _AboutSection({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.grey,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(icon, color: AppColors.grey, size: 20),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.grey, fontSize: 12),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: AppColors.black,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SocialChip extends StatelessWidget {
  final String label;
  final Color color;

  const _SocialChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      indent: 20,
      endIndent: 20,
      color: Color(0xFFEEEEEE),
    );
  }
}
