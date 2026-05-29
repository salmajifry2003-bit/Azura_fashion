import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/language_provider.dart';
import 'about_app_page.dart';
import 'privacy_policy_page.dart';
import 'terms_of_service_page.dart';
import '../../core/providers/biometric_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Local state for UI toggles
  bool _pushNotificationsEnabled = true;

  final List<String> _languages = [
    'English',
    'Sinhala',
    'Tamil',
    'French',
    'Spanish',
  ];

  void _showLanguageSelector(BuildContext context, LanguageProvider langProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                langProvider.translate('select_language'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ..._languages.map((lang) {
                final isSelected = langProvider.selectedLanguage == lang;
                return ListTile(
                  title: Text(
                    lang,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primary : null,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    langProvider.setLanguage(lang);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).clearSnackBars();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Language changed to $lang',
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(langProvider.translate('settings')),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── APP SETTINGS ────────────────────────────────────────────────
            _SectionLabel(langProvider.translate('app_settings')),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.notifications_none,
                    label: langProvider.translate('push_notifications'),
                    trailingWidget: Switch(
                      value: _pushNotificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _pushNotificationsEnabled = value;
                        });
                        _showSuccessSnackBar(
                          context,
                          value
                              ? 'Notifications enabled'
                              : 'Notifications disabled',
                        );
                      },
                      activeThumbColor: AppColors.primary,
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.dark_mode_outlined,
                    label: langProvider.translate('dark_mode'),
                    trailingWidget: Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme(value);
                        _showSuccessSnackBar(
                          context,
                          value ? 'Dark mode enabled' : 'Light mode enabled',
                        );
                      },
                      activeThumbColor: AppColors.primary,
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.language,
                    label: langProvider.translate('language'),
                    trailingWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          langProvider.selectedLanguage,
                          style: const TextStyle(color: AppColors.grey),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right, color: AppColors.grey, size: 20),
                      ],
                    ),
                    onTap: () => _showLanguageSelector(context, langProvider),
                  ),
                  Consumer<BiometricProvider>(
                    builder: (context, bioProvider, _) {
                      return _MenuTile(
                        icon: Icons.fingerprint,
                        label: 'Biometric Authentication',
                        trailingWidget: Switch(
                          value: bioProvider.isBiometricEnabled,
                          onChanged: (value) async {
                            final success = await bioProvider
                                .setBiometricEnabled(value);
                            if (success && context.mounted) {
                              _showSuccessSnackBar(
                                context,
                                value
                                    ? 'Biometrics enabled'
                                    : 'Biometrics disabled',
                              );
                            } else if (!success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Biometric authentication failed'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                          activeThumbColor: AppColors.primary,
                        ),
                        isLast: true,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── SUPPORT ─────────────────────────────────────────────────────
            _SectionLabel(langProvider.translate('support')),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.privacy_tip_outlined,
                    label: langProvider.translate('privacy_policy'),
                    onTap: () => _showSupportBottomSheet(
                      context,
                      langProvider.translate('privacy_policy'),
                      const PrivacyPolicyPage(),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.description_outlined,
                    label: langProvider.translate('terms_of_service'),
                    onTap: () => _showSupportBottomSheet(
                      context,
                      langProvider.translate('terms_of_service'),
                      const TermsOfServicePage(),
                    ),
                  ),
                  _MenuTile(
                    icon: Icons.info_outline,
                    label: langProvider.translate('about_app'),
                    onTap: () => _showSupportBottomSheet(
                      context,
                      langProvider.translate('about_app'),
                      const AboutAppPage(),
                    ),
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  void _showSupportBottomSheet(BuildContext context, String title, Widget page) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                child: page,
              ),
            ),
          ],
        ),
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
  final VoidCallback? onTap;
  final bool isLast;
  final Widget? trailingWidget;

  const _MenuTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.isLast = false,
    this.trailingWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
          leading: Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            size: 22,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          trailing: trailingWidget ??
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                size: 20,
              ),
          onTap: onTap,
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 20,
            endIndent: 20,
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}
