import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:flutter_frontend/core/network/socket_service.dart';
import 'package:flutter_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_frontend/features/chat/data/models/chat_model.dart';
import 'package:flutter_frontend/features/chat/data/models/message_model.dart';
import 'package:flutter_frontend/features/chat/data/repositories/chat_repository.dart';

class ChatState {
  final List<ChatModel> chats;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final int? activeChatId;

  const ChatState({
    this.chats = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.activeChatId,
  });

  ChatState copyWith({
    List<ChatModel>? chats,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    int? activeChatId,
  }) {
    return ChatState(
      chats: chats ?? this.chats,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
      activeChatId: activeChatId ?? this.activeChatId,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repository = ChatRepository();
  final SocketService _socketService = SocketService();
  final Ref _ref;

  ChatNotifier(this._ref) : super(const ChatState()) {
    _initSocketListeners();
  }

  void _initSocketListeners() {
    // 1. Receive Realtime Message
    _socketService.onReceiveMessage((data) {
      if (data is! Map) return;
      final rawMap = Map<String, dynamic>.from(data);
      final newMsg = MessageModel.fromJson(rawMap);
      final currentUser = _ref.read(authProvider).user;
      final isMe = currentUser != null && newMsg.senderId == currentUser.id;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == newMsg.chatId) {
          // Replace matching optimistic message or append
          final msgIndex = chat.messages.indexWhere(
            (m) => (m.tempId != null && m.tempId == newMsg.tempId) || (m.id != 0 && m.id == newMsg.id),
          );

          List<MessageModel> updatedMessages;
          if (msgIndex >= 0) {
            updatedMessages = List.from(chat.messages);
            updatedMessages[msgIndex] = newMsg;
          } else {
            updatedMessages = [...chat.messages, newMsg];
          }

          return chat.copyWith(
            message: newMsg.content.isNotEmpty ? newMsg.content : (newMsg.isImage ? '📷 Photo' : ''),
            time: DateFormat('h:mm a').format(newMsg.createdAt),
            unread: (isMe || state.activeChatId == chat.id) ? chat.unread : chat.unread + 1,
            messages: updatedMessages,
          );
        }
        return chat;
      }).toList();

      state = state.copyWith(chats: updatedChats);
    });

    // 2. Typing Started
    _socketService.onTypingStarted((data) {
      final chatId = data is Map ? data['chatId'] : data;
      final id = chatId is int ? chatId : int.tryParse(chatId.toString());
      if (id == null) return;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == id) {
          return chat.copyWith(isTyping: true);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    });

    // 3. Typing Stopped
    _socketService.onTypingStopped((data) {
      final chatId = data is Map ? data['chatId'] : data;
      final id = chatId is int ? chatId : int.tryParse(chatId.toString());
      if (id == null) return;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == id) {
          return chat.copyWith(isTyping: false);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    });

    // 4. Messages Read Receipt
    _socketService.onMessagesRead((data) {
      final chatId = data is Map ? data['chatId'] : data;
      final id = chatId is int ? chatId : int.tryParse(chatId.toString());
      if (id == null) return;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == id) {
          final msgs = chat.messages.map((m) => m.copyWith(isRead: true, status: 'read')).toList();
          return chat.copyWith(messages: msgs, unread: 0);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    });

    // 5. Presence: Online
    _socketService.onUserOnline((data) {
      if (data is! Map) return;
      final userId = data['userId'] is int ? data['userId'] : int.tryParse(data['userId']?.toString() ?? '0');
      if (userId == null) return;

      final updatedChats = state.chats.map((chat) {
        if (chat.otherUser?.id == userId) {
          return chat.copyWith(isOnline: true);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    });

    // 6. Presence: Offline
    _socketService.onUserOffline((data) {
      if (data is! Map) return;
      final userId = data['userId'] is int ? data['userId'] : int.tryParse(data['userId']?.toString() ?? '0');
      if (userId == null) return;
      final lastSeen = data['lastSeen'] != null ? DateTime.tryParse(data['lastSeen'].toString()) : null;

      final updatedChats = state.chats.map((chat) {
        if (chat.otherUser?.id == userId) {
          return chat.copyWith(isOnline: false, lastSeen: lastSeen);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    });
  }

  void setActiveChat(int? chatId) {
    if (state.activeChatId != null && state.activeChatId != chatId) {
      _socketService.leaveChat(state.activeChatId!);
    }

    state = state.copyWith(activeChatId: chatId);
    if (chatId != null) {
      _socketService.joinChat(chatId);
      _socketService.emitMarkRead(chatId);
      markAsRead(chatId);
    }
  }

  Future<void> fetchChats() async {
    final user = _ref.read(authProvider).user;
    if (user == null) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final chats = await _repository.getUserChats();
      state = state.copyWith(chats: chats, isLoading: false);
    } catch (e) {
      debugPrint('Fetch chats error: $e');
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to load conversations');
    }
  }

  Future<void> fetchMessages(int chatId) async {
    try {
      final result = await _repository.getMessages(chatId, limit: 30);
      final List<MessageModel> messages = result['messages'] as List<MessageModel>;
      final bool hasMore = result['hasMore'] as bool;
      final String? nextCursor = result['nextCursor'] as String?;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == chatId) {
          return chat.copyWith(
            messages: messages,
            hasMoreMessages: hasMore,
            nextCursor: nextCursor,
          );
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    } catch (e) {
      debugPrint('Fetch messages error: $e');
    }
  }

  Future<void> loadMoreMessages(int chatId) async {
    final currentChat = state.chats.firstWhere(
      (c) => c.id == chatId,
      orElse: () => ChatModel(id: 0, name: '', avatar: '', message: '', time: '', unread: 0),
    );

    if (currentChat.id == 0 || !currentChat.hasMoreMessages || state.isLoadingMore) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);

    try {
      final result = await _repository.getMessages(
        chatId,
        before: currentChat.nextCursor,
        limit: 30,
      );

      final List<MessageModel> olderMessages = result['messages'] as List<MessageModel>;
      final bool hasMore = result['hasMore'] as bool;
      final String? nextCursor = result['nextCursor'] as String?;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == chatId) {
          // Prepend older messages
          final combined = [...olderMessages, ...chat.messages];
          return chat.copyWith(
            messages: combined,
            hasMoreMessages: hasMore,
            nextCursor: nextCursor,
          );
        }
        return chat;
      }).toList();

      state = state.copyWith(chats: updatedChats, isLoadingMore: false);
    } catch (e) {
      debugPrint('Error loading more messages: $e');
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> sendMessage(int chatId, String text) async {
    final user = _ref.read(authProvider).user;
    if (user == null || text.trim().isEmpty) return;

    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final optimisticMsg = MessageModel(
      id: 0,
      chatId: chatId,
      senderId: user.id,
      content: text.trim(),
      messageType: 'text',
      status: 'sending',
      createdAt: DateTime.now(),
      tempId: tempId,
    );

    // 1. Optimistic Update
    _appendOptimisticMessage(chatId, optimisticMsg);

    try {
      // 2. Persist via REST / Socket
      final savedMessage = await _repository.sendTextMessage(chatId, text.trim(), tempId: tempId);

      _socketService.sendMessage({
        ...savedMessage.toJson(),
        'chatId': chatId,
        'tempId': tempId,
      });

      _updateOptimisticMessage(chatId, tempId, savedMessage);
    } catch (e) {
      debugPrint('Send message error: $e');
      _markMessageFailed(chatId, tempId);
    }
  }

  Future<void> sendImageMessage(int chatId, String filePath) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return;

    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final optimisticMsg = MessageModel(
      id: 0,
      chatId: chatId,
      senderId: user.id,
      content: '',
      messageType: 'image',
      fileUrl: filePath,
      status: 'sending',
      createdAt: DateTime.now(),
      tempId: tempId,
    );

    _appendOptimisticMessage(chatId, optimisticMsg);

    try {
      final savedMessage = await _repository.sendFileMessage(chatId, filePath, tempId: tempId);

      _socketService.sendMessage({
        ...savedMessage.toJson(),
        'chatId': chatId,
        'tempId': tempId,
      });

      _updateOptimisticMessage(chatId, tempId, savedMessage);
    } catch (e) {
      debugPrint('Send image error: $e');
      _markMessageFailed(chatId, tempId);
    }
  }

  Future<void> retryFailedMessage(int chatId, MessageModel failedMsg) async {
    if (failedMsg.isImage && failedMsg.fileUrl != null) {
      await sendImageMessage(chatId, failedMsg.fileUrl!);
    } else {
      await sendMessage(chatId, failedMsg.content);
    }
  }

  void _appendOptimisticMessage(int chatId, MessageModel optimisticMsg) {
    final updatedChats = state.chats.map((chat) {
      if (chat.id == chatId) {
        return chat.copyWith(
          message: optimisticMsg.content.isNotEmpty ? optimisticMsg.content : '📷 Photo',
          time: DateFormat('h:mm a').format(optimisticMsg.createdAt),
          messages: [...chat.messages, optimisticMsg],
        );
      }
      return chat;
    }).toList();
    state = state.copyWith(chats: updatedChats);
  }

  void _updateOptimisticMessage(int chatId, String tempId, MessageModel savedMsg) {
    final updatedChats = state.chats.map((chat) {
      if (chat.id == chatId) {
        final msgs = chat.messages.map((m) {
          if (m.tempId == tempId) {
            return savedMsg;
          }
          return m;
        }).toList();
        return chat.copyWith(messages: msgs);
      }
      return chat;
    }).toList();
    state = state.copyWith(chats: updatedChats);
  }

  void _markMessageFailed(int chatId, String tempId) {
    final updatedChats = state.chats.map((chat) {
      if (chat.id == chatId) {
        final msgs = chat.messages.map((m) {
          if (m.tempId == tempId) {
            return m.copyWith(status: 'failed');
          }
          return m;
        }).toList();
        return chat.copyWith(messages: msgs);
      }
      return chat;
    }).toList();
    state = state.copyWith(chats: updatedChats);
  }

  Future<void> markAsRead(int chatId) async {
    try {
      await _repository.markAsRead(chatId);
      final updatedChats = state.chats.map((chat) {
        if (chat.id == chatId) {
          return chat.copyWith(unread: 0);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    } catch (e) {
      debugPrint('Mark as read error: $e');
    }
  }

  Future<ChatModel?> createChat(int targetUserId) async {
    try {
      final newChat = await _repository.createChat(targetUserId);
      final exists = state.chats.any((c) => c.id == newChat.id);
      if (!exists) {
        state = state.copyWith(chats: [newChat, ...state.chats]);
      }
      return newChat;
    } catch (e) {
      debugPrint('Create chat error: $e');
      return null;
    }
  }

  void emitTypingStarted(int chatId) {
    _socketService.emitTypingStarted(chatId);
  }

  void emitTypingStopped(int chatId) {
    _socketService.emitTypingStopped(chatId);
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});
