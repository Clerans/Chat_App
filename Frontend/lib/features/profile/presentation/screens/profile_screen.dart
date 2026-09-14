import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Edit Display Name', style: TextStyle(color: AppColors.darkText)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AppColors.darkText),
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            hintStyle: TextStyle(color: AppColors.darkTextSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.darkTextSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.darkPrimary),
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                Navigator.pop(dialogCtx);
                await ref.read(authProvider.notifier).updateProfile(name: newName);
              }
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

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
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final displayIdentifier = (user?.phoneNumber != null && user!.phoneNumber!.isNotEmpty)
        ? user.phoneNumber!
        : (user?.email.isNotEmpty == true ? user!.email : 'Online');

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
                    GestureDetector(
                      onTap: _handleEditPhoto,
                      child: Stack(
                        children: [
                          CustomAvatar(
                            uri: user?.avatarUrl,
                            name: user?.name,
                            size: 64,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.darkPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user?.name ?? 'User',
                                  style: const TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: AppTypography.sizeL,
                                    fontWeight: AppTypography.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  AppIcons.edit2,
                                  color: AppColors.darkPrimary,
                                  size: 16,
                                ),
                                onPressed: () => _showEditNameDialog(user?.name ?? ''),
                              ),
                            ],
                          ),
                          Text(
                            displayIdentifier,
                            style: const TextStyle(
                              color: AppColors.darkTextSecondary,
                              fontSize: AppTypography.sizeS,
                            ),
                          ),
                        ],
                      ),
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
                      icon: AppIcons.messageSquare,
                      title: 'Chats',
                      onTap: () => context.go('/home'),
                    ),
                    _buildProfileItem(
                      icon: AppIcons.bell,
                      title: 'Settings & Notifications',
                      onTap: () => context.push('/settings'),
                    ),
                    _buildProfileItem(
                      icon: AppIcons.logOut,
                      title: 'Log Out',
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
                          ? AppColors.darkDanger.withValues(alpha: 0.12)
                          : AppColors.darkPrimary.withValues(alpha: 0.12),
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
