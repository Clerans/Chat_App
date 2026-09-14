import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/shared/widgets/custom_avatar.dart';
import 'package:flutter_frontend/shared/widgets/empty_state_widget.dart';
import 'package:flutter_frontend/shared/widgets/error_state_widget.dart';
import 'package:flutter_frontend/shared/widgets/loading_skeleton.dart';
import 'package:flutter_frontend/features/chat/data/models/chat_model.dart';
import 'package:flutter_frontend/features/chat/presentation/providers/chat_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatProvider.notifier).fetchChats();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    final filteredChats = chatState.chats.where((chat) {
      if (_searchQuery.trim().isEmpty) return true;
      return chat.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          chat.message.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.l,
                right: AppSpacing.l,
                top: AppSpacing.l,
                bottom: AppSpacing.s,
              ),
              child: Text(
                'Chats',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 28,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(24),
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
                          setState(() => _searchQuery = val);
                        },
                        style: const TextStyle(
                          color: AppColors.darkText,
                          fontSize: AppTypography.sizeM,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search conversations...',
                          hintStyle: TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: AppTypography.sizeM,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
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

            // Chat List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkPrimary,
                backgroundColor: AppColors.darkSurface,
                onRefresh: () async {
                  await ref.read(chatProvider.notifier).fetchChats();
                },
                child: chatState.isLoading && chatState.chats.isEmpty
                    ? const LoadingSkeletonList(count: 7)
                    : chatState.errorMessage != null && chatState.chats.isEmpty
                        ? ErrorStateWidget(
                            title: 'Unable to Load Chats',
                            message: chatState.errorMessage!,
                            onRetry: () => ref.read(chatProvider.notifier).fetchChats(),
                          )
                        : filteredChats.isEmpty
                            ? (_searchQuery.isNotEmpty
                                ? EmptyStateWidget(
                                    icon: AppIcons.search,
                                    title: 'No Results Found',
                                    description: 'No conversations matching "$_searchQuery"',
                                    buttonText: 'Clear Search',
                                    onButtonPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : EmptyStateWidget(
                                    icon: AppIcons.messageSquare,
                                    title: 'No Conversations Yet',
                                    description: 'Start a secure conversation with someone from your contacts.',
                                    buttonText: 'Find Contacts',
                                    onButtonPressed: () {
                                      // Trigger contacts refresh
                                      ref.read(chatProvider.notifier).fetchChats();
                                    },
                                  ))
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                                itemCount: filteredChats.length,
                                itemBuilder: (context, index) {
                                  final chat = filteredChats[index];
                                  return _buildChatItem(chat);
                                },
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatItem(ChatModel chat) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.push('/chat', extra: {
            'chatId': chat.id,
            'name': chat.name,
            'avatar': chat.avatar,
            'otherUser': chat.otherUser,
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          child: Row(
            children: [
              CustomAvatar(
                uri: chat.avatar,
                name: chat.name,
                size: 60,
                isOnline: chat.isOnline,
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            chat.name,
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: AppTypography.sizeL,
                              fontWeight: AppTypography.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          chat.unread > 0 ? 'New' : chat.time,
                          style: const TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: AppTypography.sizeS,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: chat.isTyping
                              ? const Text(
                                  'typing...',
                                  style: TextStyle(
                                    color: AppColors.darkPrimary,
                                    fontSize: AppTypography.sizeM,
                                    fontWeight: AppTypography.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Text(
                                  chat.message,
                                  style: TextStyle(
                                    color: chat.unread > 0
                                        ? AppColors.darkText
                                        : AppColors.darkTextSecondary,
                                    fontSize: AppTypography.sizeM,
                                    fontWeight: chat.unread > 0
                                        ? AppTypography.medium
                                        : AppTypography.regular,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                        ),
                        if (chat.unread > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.darkPrimary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                            child: Center(
                              child: Text(
                                '${chat.unread}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: AppTypography.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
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
}
