import '../../../../core/constants/api_constants.dart';
import '../../../auth/data/models/user_model.dart';
import 'message_model.dart';

class ChatModel {
  final int id;
  final String name;
  final String avatar;
  final String message;
  final String time;
  final int unread;
  final bool isGroup;
  final UserModel? otherUser;
  final bool isTyping;
  final bool isOnline;
  final DateTime? lastSeen;
  final List<MessageModel> messages;
  final bool hasMoreMessages;
  final String? nextCursor;

  const ChatModel({
    required this.id,
    required this.name,
    required this.avatar,
    required this.message,
    required this.time,
    required this.unread,
    this.isGroup = false,
    this.otherUser,
    this.isTyping = false,
    this.isOnline = false,
    this.lastSeen,
    this.messages = const [],
    this.hasMoreMessages = true,
    this.nextCursor,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    UserModel? otherUser;
    String resolvedName = json['name']?.toString() ?? 'Chat';
    String resolvedAvatar = '';
    bool isOnline = false;
    DateTime? lastSeen;

    if (json['other_users'] is List && (json['other_users'] as List).isNotEmpty) {
      final firstOther = (json['other_users'] as List).first;
      if (firstOther is Map<String, dynamic>) {
        otherUser = UserModel.fromJson(firstOther);
        resolvedName = otherUser.name;
        resolvedAvatar = otherUser.avatarUrl;
        lastSeen = otherUser.lastSeen;
        if (lastSeen != null) {
          isOnline = DateTime.now().difference(lastSeen).inMinutes < 5;
        }
      }
    }

    final rawLastMessage = json['last_message']?.toString() ?? '';
    final rawLastMessageType = json['last_message_type']?.toString();
    final displayMessage = rawLastMessage.isNotEmpty
        ? rawLastMessage
        : (rawLastMessageType == 'image' ? '📷 Photo' : '');

    return ChatModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: resolvedName,
      avatar: resolvedAvatar.isNotEmpty
          ? resolvedAvatar
          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(resolvedName)}&background=2AABEE&color=fff&size=200',
      message: displayMessage,
      time: json['last_message_time']?.toString() ?? '',
      unread: json['unread_count'] is int ? json['unread_count'] : int.tryParse(json['unread_count']?.toString() ?? '0') ?? 0,
      isGroup: json['is_group'] == true,
      otherUser: otherUser,
      isTyping: false,
      isOnline: isOnline,
      lastSeen: lastSeen,
      messages: const [],
      hasMoreMessages: true,
      nextCursor: null,
    );
  }

  ChatModel copyWith({
    int? id,
    String? name,
    String? avatar,
    String? message,
    String? time,
    int? unread,
    bool? isGroup,
    UserModel? otherUser,
    bool? isTyping,
    bool? isOnline,
    DateTime? lastSeen,
    List<MessageModel>? messages,
    bool? hasMoreMessages,
    String? nextCursor,
  }) {
    return ChatModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      message: message ?? this.message,
      time: time ?? this.time,
      unread: unread ?? this.unread,
      isGroup: isGroup ?? this.isGroup,
      otherUser: otherUser ?? this.otherUser,
      isTyping: isTyping ?? this.isTyping,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      messages: messages ?? this.messages,
      hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
      nextCursor: nextCursor ?? this.nextCursor,
    );
  }
}
