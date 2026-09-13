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
  final String? errorMessage;
  final int? activeChatId;

  const ChatState({
    this.chats = const [],
    this.isLoading = false,
    this.errorMessage,
    this.activeChatId,
  });

  ChatState copyWith({
    List<ChatModel>? chats,
    bool? isLoading,
    String? errorMessage,
    int? activeChatId,
  }) {
    return ChatState(
      chats: chats ?? this.chats,
      isLoading: isLoading ?? this.isLoading,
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
    _socketService.onReceiveMessage((data) {
      if (data is! Map) return;
      final rawMap = Map<String, dynamic>.from(data);
      final newMsg = MessageModel.fromJson(rawMap);
      final currentUser = _ref.read(authProvider).user;
      final isMe = currentUser != null && newMsg.senderId == currentUser.id;

      final updatedChats = state.chats.map((chat) {
        if (chat.id == newMsg.chatId) {
          final alreadyExists = chat.messages.any((m) => m.id == newMsg.id && m.id != 0);
          final updatedMessages = alreadyExists
              ? chat.messages
              : [...chat.messages, newMsg];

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

    _socketService.onTyping((chatId) {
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

    _socketService.onStopTyping((chatId) {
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
  }

  void setActiveChat(int? chatId) {
    state = state.copyWith(activeChatId: chatId);
    if (chatId != null) {
      _socketService.joinChat(chatId);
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
      final messages = await _repository.getMessages(chatId);
      final updatedChats = state.chats.map((chat) {
        if (chat.id == chatId) {
          return chat.copyWith(messages: messages);
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    } catch (e) {
      debugPrint('Fetch messages error: $e');
    }
  }

  Future<void> sendMessage(int chatId, String text) async {
    final user = _ref.read(authProvider).user;
    if (user == null || text.trim().isEmpty) return;

    try {
      final savedMessage = await _repository.sendTextMessage(chatId, text.trim());
      _socketService.sendMessage({
        ...savedMessage.toJson(),
        'chatId': chatId,
      });

      // Optimistic update
      final updatedChats = state.chats.map((chat) {
        if (chat.id == chatId) {
          final alreadyHas = chat.messages.any((m) => m.id == savedMessage.id);
          final msgs = alreadyHas ? chat.messages : [...chat.messages, savedMessage];
          return chat.copyWith(
            message: savedMessage.content,
            time: DateFormat('h:mm a').format(savedMessage.createdAt),
            messages: msgs,
          );
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    } catch (e) {
      debugPrint('Send message error: $e');
    }
  }

  Future<void> sendImageMessage(int chatId, String filePath) async {
    try {
      final savedMessage = await _repository.sendFileMessage(chatId, filePath);
      _socketService.sendMessage({
        ...savedMessage.toJson(),
        'chatId': chatId,
      });

      final updatedChats = state.chats.map((chat) {
        if (chat.id == chatId) {
          final msgs = [...chat.messages, savedMessage];
          return chat.copyWith(
            message: '📷 Photo',
            time: DateFormat('h:mm a').format(savedMessage.createdAt),
            messages: msgs,
          );
        }
        return chat;
      }).toList();
      state = state.copyWith(chats: updatedChats);
    } catch (e) {
      debugPrint('Send file message error: $e');
    }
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

  Future<ChatModel?> createChat(int userId) async {
    try {
      final newChat = await _repository.createChat(userId);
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

  void emitTyping(int chatId) {
    _socketService.emitTyping(chatId);
  }

  void emitStopTyping(int chatId) {
    _socketService.emitStopTyping(chatId);
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});
