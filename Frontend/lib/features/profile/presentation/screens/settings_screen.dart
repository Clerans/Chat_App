import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifications = true;

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Confirm Logout', style: TextStyle(color: AppColors.darkText)),
        content: const Text(
          'Are you sure you want to log out of your account?',
          style: TextStyle(color: AppColors.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.darkTextSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.darkDanger),
            onPressed: () async {
              final router = GoRouter.of(context);
              Navigator.pop(dialogCtx);
              await ref.read(authProvider.notifier).logout();
              if (mounted) {
                router.go('/login');
              }
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(AppIcons.arrowLeft, color: AppColors.darkText),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: AppTypography.sizeXl,
            fontWeight: AppTypography.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.m),
          child: Column(
            children: [
              // Section 1: Preferences
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                ),
                child: Column(
                  children: [
                    _buildSettingsItem(
                      icon: AppIcons.bell,
                      title: 'Push Notifications',
                      isSwitch: true,
                      switchValue: _notifications,
                      onSwitchChanged: (val) {
                        setState(() => _notifications = val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(val ? 'Notifications enabled' : 'Notifications muted'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    _buildSettingsItem(
                      icon: AppIcons.lock,
                      title: 'Privacy & Security',
                      subtitle: 'Encrypted TLS Connection & Token Auth',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Section 2: Account & Support
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                ),
                child: Column(
                  children: [
                    _buildSettingsItem(
                      icon: AppIcons.helpCircle,
                      title: 'About Chat App',
                      subtitle: 'Version 1.0.0 (Production)',
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'Realtime Chat App',
                          applicationVersion: '1.0.0',
                          applicationLegalese: '© 2026 Production Chat App',
                        );
                      },
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    _buildSettingsItem(
                      icon: AppIcons.logOut,
                      title: 'Logout',
                      isDanger: true,
                      onTap: _confirmLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    bool isSwitch = false,
    bool switchValue = false,
    ValueChanged<bool>? onSwitchChanged,
    bool isDanger = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isSwitch ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.m),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isDanger
                          ? AppColors.darkDanger.withValues(alpha: 0.12)
                          : AppColors.darkBackground,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        color: isDanger ? AppColors.darkDanger : AppColors.darkTextSecondary,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isDanger ? AppColors.darkDanger : AppColors.darkText,
                          fontSize: AppTypography.sizeM,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: AppTypography.sizeXs,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (isSwitch)
                Switch(
                  value: switchValue,
                  onChanged: onSwitchChanged,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.darkPrimary,
                  inactiveTrackColor: AppColors.darkBorder,
                  inactiveThumbColor: const Color(0xFFF4F3F4),
                )
              else
                const Icon(
                  AppIcons.chevronRight,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
