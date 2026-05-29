import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/biometric_provider.dart';
import 'pages/wishlist_page.dart';
import 'pages/my_orders_page.dart';
import 'pages/shipping_addresses_page.dart';
import 'pages/payment_methods_page.dart';
import 'pages/edit_profile_page.dart';
import 'pages/my_reviews_page.dart';
import '../settings/settings_screen.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(langProvider.translate('my_profile')),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: Theme.of(context).colorScheme.onSurface),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.user;
          if (user == null) return const Center(child: CircularProgressIndicator());

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final userData = snapshot.data?.data() as Map<String, dynamic>?;
              final userName = userData?['fullName'] ?? user.displayName ?? 'User';
              final userEmail = userData?['email'] ?? user.email ?? '';

              return SingleChildScrollView(
                child: Column(
                  children: [
                    // ── Header ───────────────────────────────────────────────────────
                    _ProfileHeader(userName: userName, userEmail: userEmail),
                    const SizedBox(height: 8),

                    // ── ACCOUNT section ───────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionLabel(langProvider.translate('account')),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                _MenuTile(
                                  icon: Icons.person_outline,
                                  label: langProvider.translate('edit_profile'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const EditProfilePage()),
                                  ),
                                ),
                                _MenuTile(
                                  icon: Icons.favorite_border,
                                  label: langProvider.translate('my_wishlist'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const WishlistPage()),
                                  ),
                                ),
                                _MenuTile(
                                  icon: Icons.rate_review_outlined,
                                  label: langProvider.translate('my_reviews'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const MyReviewsPage()),
                                  ),
                                ),
                                _MenuTile(
                                  icon: Icons.location_on_outlined,
                                  label: langProvider.translate('my_addresses'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const ShippingAddressesPage()),
                                  ),
                                ),
                                _MenuTile(
                                  icon: Icons.credit_card_outlined,
                                  label: langProvider.translate('payment_methods'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const PaymentMethodsPage()),
                                  ),
                                  isLast: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ── ORDERS section ────────────────────────────────────────
                          _SectionLabel(langProvider.translate('orders')),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                _MenuTile(
                                  icon: Icons.receipt_long_outlined,
                                  label: langProvider.translate('order_history'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const MyOrdersPage()),
                                  ),
                                  isLast: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ── Logout ────────────────────────────────────────────────
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: _MenuTile(
                              icon: Icons.logout,
                              label: langProvider.translate('log_out'),
                              onTap: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: Theme.of(context).colorScheme.surface,
                                    title: Text(langProvider.translate('log_out')),
                                    content: const Text('Are you sure you want to log out?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('Cancel', style: TextStyle(color: AppColors.grey)),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Log Out', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  // Clear all user settings before logout
                                  if (context.mounted) {
                                    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                                    final bioProvider = Provider.of<BiometricProvider>(context, listen: false);
                                    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
                                    
                                    await themeProvider.resetTheme();
                                    await bioProvider.resetSettings();
                                    languageProvider.resetLanguage();
                                  }

                                  await authProvider.logout();
                                  
                                  if (context.mounted) {
                                    await Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                                      (route) => false,
                                    );
                                  }
                                }
                              },
                              isDestructive: true,
                              isLast: true,
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final String userName;
  final String userEmail;

  const _ProfileHeader({required this.userName, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 24, bottom: 32, left: 20, right: 20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 54,
            backgroundColor: AppColors.primaryLight.withValues(alpha: 0.2),
            child: const Icon(Icons.person, size: 64, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          Text(
            userName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            userEmail,
            style: const TextStyle(fontSize: 14, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section label
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: AppColors.grey,
        letterSpacing: 1.2,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Menu tile
// ─────────────────────────────────────────────────────────────────────────────
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isLast;
  final bool isDestructive;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isLast = false,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDestructive ? Colors.red : Theme.of(context).colorScheme.onSurface;
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
          leading: Icon(
            icon,
            color: isDestructive ? Colors.red : AppColors.grey,
            size: 22,
          ),
          title: Text(
            label,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textColor),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: AppColors.grey.withValues(alpha: 0.5),
            size: 20,
          ),
          onTap: onTap,
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 20,
            endIndent: 20,
            color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
          ),
      ],
    );
  }
}
