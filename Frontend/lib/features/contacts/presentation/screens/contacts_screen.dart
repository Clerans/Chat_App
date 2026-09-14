import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/shared/widgets/custom_avatar.dart';
import 'package:flutter_frontend/shared/widgets/empty_state_widget.dart';
import 'package:flutter_frontend/shared/widgets/loading_skeleton.dart';
import 'package:flutter_frontend/features/auth/data/models/user_model.dart';
import 'package:flutter_frontend/features/chat/presentation/providers/chat_provider.dart';
import '../providers/contacts_provider.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateChat(UserModel user) async {
    final chat = await ref.read(chatProvider.notifier).createChat(user.id);
    if (chat != null && mounted) {
      context.push('/chat', extra: {
        'chatId': chat.id,
        'name': chat.name.isNotEmpty ? chat.name : user.name,
        'avatar': chat.avatar.isNotEmpty ? chat.avatar : user.avatarUrl,
        'otherUser': user,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = ref.watch(contactsProvider);
    final groups = contactsState.groupedContacts;
    final sortedKeys = groups.keys.toList()..sort();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.darkPrimary,
        elevation: 8,
        shape: const CircleBorder(),
        onPressed: () {},
        child: const Icon(AppIcons.plus, color: Colors.white, size: 28),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.l,
                right: AppSpacing.l,
                top: AppSpacing.s,
                bottom: AppSpacing.m,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.darkPrimary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            AppIcons.user,
                            color: AppColors.darkPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      const Text(
                        'Contacts',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: AppTypography.sizeXl,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      ref.read(contactsProvider.notifier).fetchContacts();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.darkSurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          AppIcons.refreshCw,
                          color: AppColors.darkPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.s),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                child: Row(
                  children: [
                    const Icon(
                      AppIcons.search,
                      color: AppColors.darkTextSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          ref.read(contactsProvider.notifier).setSearchQuery(val);
                        },
                        style: const TextStyle(
                          color: AppColors.darkText,
                          fontSize: AppTypography.sizeM,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search contacts...',
                          hintStyle: TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: AppTypography.sizeM,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          ref.read(contactsProvider.notifier).setSearchQuery('');
                        },
                        child: const Icon(
                          Icons.clear,
                          color: AppColors.darkTextSecondary,
                          size: 18,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Contact List with Sections
            Expanded(
              child: contactsState.isLoading && sortedKeys.isEmpty
                  ? const LoadingSkeletonList(count: 6)
                  : sortedKeys.isEmpty
                      ? EmptyStateWidget(
                          icon: AppIcons.users,
                          title: 'No Contacts Found',
                          description: _searchController.text.isNotEmpty
                              ? 'No users matching "${_searchController.text}"'
                              : 'No other registered users in the network yet.',
                          buttonText: 'Refresh',
                          onButtonPressed: () {
                            ref.read(contactsProvider.notifier).fetchContacts();
                          },
                        )
                      : RefreshIndicator(
                          color: AppColors.darkPrimary,
                          backgroundColor: AppColors.darkSurface,
                          onRefresh: () async {
                            await ref.read(contactsProvider.notifier).fetchContacts();
                          },
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                            itemCount: sortedKeys.length,
                            itemBuilder: (context, index) {
                              final key = sortedKeys[index];
                              final users = groups[key] ?? [];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                                    child: Text(
                                      key,
                                      style: const TextStyle(
                                        color: AppColors.darkPrimary,
                                        fontSize: AppTypography.sizeM,
                                        fontWeight: AppTypography.bold,
                                      ),
                                    ),
                                  ),
                                  ...users.map((user) => _buildContactItem(user)),
                                ],
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      child: Row(
        children: [
          CustomAvatar(
            uri: user.profileImage != null ? user.avatarUrl : null,
            name: user.name,
            size: 50,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: AppColors.darkText,
                    fontSize: AppTypography.sizeM,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: const TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeS,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _handleCreateChat(user),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusL),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: const Text(
                'Message',
                style: TextStyle(
                  color: AppColors.darkPrimary,
                  fontSize: AppTypography.sizeS,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
