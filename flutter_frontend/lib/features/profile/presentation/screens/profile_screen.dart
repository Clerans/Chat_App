import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/shared/widgets/custom_avatar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _handleEditPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null) {
        final success = await ref.read(authProvider.notifier).updateProfile(
              imagePath: picked.path,
            );
        if (mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile picture updated successfully')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error editing photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            children: [
              // Header Profile Section
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.darkBorder),
                  ),
                ),
                child: Row(
                  children: [
                    CustomAvatar(
                      uri: user?.avatarUrl,
                      name: user?.name,
                      size: 60,
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'User',
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: AppTypography.sizeL,
                              fontWeight: AppTypography.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? 'email@example.com',
                            style: const TextStyle(
                              color: AppColors.darkTextSecondary,
                              fontSize: AppTypography.sizeS,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        AppIcons.edit2,
                        color: AppColors.darkOnline,
                        size: 20,
                      ),
                      onPressed: _handleEditPhoto,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.m),

              // Menu Items
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: Column(
                  children: [
                    _buildProfileItem(
                      icon: AppIcons.key,
                      title: 'Account',
                      onTap: () {},
                    ),
                    _buildProfileItem(
                      icon: AppIcons.lock,
                      title: 'Privacy',
                      onTap: () {},
                    ),
                    _buildProfileItem(
                      icon: AppIcons.messageSquare,
                      title: 'Chat',
                      onTap: () => context.go('/home'),
                    ),
                    _buildProfileItem(
                      icon: AppIcons.bell,
                      title: 'Notification',
                      onTap: () => context.push('/settings'),
                    ),
                    _buildProfileItem(
                      icon: AppIcons.globe,
                      title: 'App Language',
                      onTap: () {},
                    ),
                    _buildProfileItem(
                      icon: AppIcons.helpCircle,
                      title: 'Help',
                      onTap: () {},
                    ),
                    _buildProfileItem(
                      icon: AppIcons.users,
                      title: 'Invite A Friend',
                      onTap: () {},
                    ),
                    _buildProfileItem(
                      icon: AppIcons.logOut,
                      title: 'Log Out',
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

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDanger
                          ? AppColors.darkDanger.withOpacity(0.12)
                          : AppColors.darkPrimary.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        color: isDanger ? AppColors.darkDanger : AppColors.darkPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Text(
                    title,
                    style: TextStyle(
                      color: isDanger ? AppColors.darkDanger : AppColors.darkText,
                      fontSize: AppTypography.sizeM,
                      fontWeight: AppTypography.medium,
                    ),
                  ),
                ],
              ),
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
