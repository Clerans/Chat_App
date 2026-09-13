import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.darkText),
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
              // Section 1
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                ),
                child: Column(
                  children: [
                    _buildSettingsItem(
                      icon: LucideIcons.user,
                      title: 'Account',
                      onTap: () {},
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    _buildSettingsItem(
                      icon: LucideIcons.bell,
                      title: 'Notifications',
                      isSwitch: true,
                      switchValue: _notifications,
                      onSwitchChanged: (val) {
                        setState(() => _notifications = val);
                      },
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    _buildSettingsItem(
                      icon: LucideIcons.lock,
                      title: 'Privacy',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Section 2
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                ),
                child: Column(
                  children: [
                    _buildSettingsItem(
                      icon: LucideIcons.helpCircle,
                      title: 'Help',
                      onTap: () {},
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    _buildSettingsItem(
                      icon: LucideIcons.logOut,
                      title: 'Logout',
                      isDanger: true,
                      onTap: () async {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          context.go('/login');
                        }
                      },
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
                          ? AppColors.darkDanger.withOpacity(0.12)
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
                  Text(
                    title,
                    style: TextStyle(
                      color: isDanger ? AppColors.darkDanger : AppColors.darkText,
                      fontSize: AppTypography.sizeM,
                    ),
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
                  LucideIcons.chevronRight,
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
