import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/shared/widgets/custom_avatar.dart';
import 'package:flutter_frontend/shared/widgets/message_bubble.dart';
import 'package:flutter_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_frontend/features/chat/data/models/chat_model.dart';
import 'package:flutter_frontend/features/chat/presentation/providers/chat_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final int chatId;
  final String name;
  final String avatar;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.name,
    required this.avatar,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  Timer? _typingTimer;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatProvider.notifier).setActiveChat(widget.chatId);
      ref.read(chatProvider.notifier).fetchMessages(widget.chatId);
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels <= _scrollController.position.minScrollExtent + 50) {
      ref.read(chatProvider.notifier).loadMoreMessages(widget.chatId);
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final hasText = text.trim().isNotEmpty;
    if (hasText != _isTyping) {
      setState(() => _isTyping = hasText);
    }

    if (hasText) {
      ref.read(chatProvider.notifier).emitTypingStarted(widget.chatId);
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(milliseconds: 2000), () {
        ref.read(chatProvider.notifier).emitTypingStopped(widget.chatId);
      });
    } else {
      _typingTimer?.cancel();
      ref.read(chatProvider.notifier).emitTypingStopped(widget.chatId);
    }
  }

  Future<void> _handleSend() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    setState(() => _isTyping = false);
    _typingTimer?.cancel();
    ref.read(chatProvider.notifier).emitTypingStopped(widget.chatId);

    await ref.read(chatProvider.notifier).sendMessage(widget.chatId, text);
    _scrollToBottom();
  }

  Future<void> _handlePickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        await ref.read(chatProvider.notifier).sendImageMessage(widget.chatId, pickedFile.path);
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Future<void> _handleTakeImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        await ref.read(chatProvider.notifier).sendImageMessage(widget.chatId, pickedFile.path);
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Error taking photo: $e');
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final currentUser = ref.watch(authProvider).user;

    final currentChat = chatState.chats.firstWhere(
      (c) => c.id == widget.chatId,
      orElse: () => ChatModel(
        id: widget.chatId,
        name: widget.name,
        avatar: widget.avatar,
        message: '',
        time: '',
        unread: 0,
      ),
    );

    final messages = currentChat.messages;
    final isRecipientTyping = currentChat.isTyping;
    final isOnline = currentChat.isOnline;

    String subtitleText;
    if (isRecipientTyping) {
      subtitleText = 'typing...';
    } else if (isOnline) {
      subtitleText = 'Online';
    } else if (currentChat.lastSeen != null) {
      subtitleText = 'Last seen ${DateFormat('MMM d, h:mm a').format(currentChat.lastSeen!)}';
    } else {
      subtitleText = 'Offline';
    }

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        leadingWidth: 40,
        leading: IconButton(
          icon: const Icon(AppIcons.arrowLeft, color: AppColors.darkText),
          onPressed: () {
            ref.read(chatProvider.notifier).setActiveChat(null);
            context.pop();
          },
        ),
        title: Row(
          children: [
            CustomAvatar(
              uri: widget.avatar,
              name: widget.name,
              size: 40,
              isOnline: isOnline,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(
                      color: AppColors.darkText,
                      fontSize: AppTypography.sizeM,
                      fontWeight: AppTypography.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitleText,
                    style: TextStyle(
                      color: isRecipientTyping
                          ? AppColors.darkPrimary
                          : (isOnline ? AppColors.darkOnline : AppColors.darkTextSecondary),
                      fontSize: AppTypography.sizeXs,
                      fontWeight: AppTypography.medium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(AppIcons.video, color: AppColors.darkText),
            onPressed: () {
              context.push('/call', extra: {
                'name': widget.name,
                'avatar': widget.avatar,
                'type': 'video',
              });
            },
          ),
          IconButton(
            icon: const Icon(AppIcons.phone, color: AppColors.darkText),
            onPressed: () {
              context.push('/call', extra: {
                'name': widget.name,
                'avatar': widget.avatar,
                'type': 'audio',
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Pagination loading indicator
          if (chatState.isLoadingMore)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.darkPrimary,
                ),
              ),
            ),

          // Messages List
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomAvatar(
                            uri: widget.avatar,
                            name: widget.name,
                            size: 64,
                          ),
                          const SizedBox(height: AppSpacing.m),
                          Text(
                            widget.name,
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: AppTypography.sizeL,
                              fontWeight: AppTypography.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const Text(
                            'Say hello to start the conversation!\nEncrypted TLS connection active.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.darkTextSecondary,
                              fontSize: AppTypography.sizeS,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.m),
                    itemCount: messages.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.l,
                            vertical: AppSpacing.m,
                          ),
                          child: Row(
                            children: const [
                              Expanded(child: Divider(color: Color(0x33808080))),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
                                child: Text(
                                  'TODAY',
                                  style: TextStyle(
                                    color: AppColors.darkTextSecondary,
                                    fontSize: AppTypography.sizeXs,
                                    fontWeight: AppTypography.medium,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: Color(0x33808080))),
                            ],
                          ),
                        );
                      }

                      final msg = messages[index - 1];
                      final isMe = currentUser != null && msg.senderId == currentUser.id;
                      return MessageBubbleWidget(
                        message: msg,
                        isMe: isMe,
                        onRetry: () {
                          ref.read(chatProvider.notifier).retryFailedMessage(widget.chatId, msg);
                        },
                      );
                    },
                  ),
          ),

          // Message Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            color: AppColors.darkBackground,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
                      child: Row(
                        children: [
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              onChanged: _onTextChanged,
                              style: const TextStyle(
                                color: AppColors.darkText,
                                fontSize: AppTypography.sizeM,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Message...',
                                hintStyle: TextStyle(
                                  color: AppColors.darkTextSecondary,
                                  fontSize: AppTypography.sizeM,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              AppIcons.paperclip,
                              color: AppColors.darkTextSecondary,
                              size: 20,
                            ),
                            onPressed: _handlePickImage,
                          ),
                          IconButton(
                            icon: const Icon(
                              AppIcons.camera,
                              color: AppColors.darkTextSecondary,
                              size: 20,
                            ),
                            onPressed: _handleTakeImage,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.darkPrimary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkPrimary.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _handleSend,
                        child: const Center(
                          child: Icon(
                            AppIcons.send,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
