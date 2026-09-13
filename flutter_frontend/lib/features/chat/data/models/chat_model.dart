import 'package:intl/intl.dart';
import 'package:flutter_frontend/core/constants/api_constants.dart';
import 'package:flutter_frontend/features/auth/data/models/user_model.dart';
import 'message_model.dart';

class ChatModel {
  final int id;
  final String name;
  final UserModel? otherUser;
  final String message;
  final String time;
  final int unread;
  final String avatar;
  final bool isTyping;
  final List<MessageModel> messages;

  ChatModel({
    required this.id,
    required this.name,
    this.otherUser,
    required this.message,
    required this.time,
    required this.unread,
    required this.avatar,
    this.isTyping = false,
    this.messages = const [],
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    UserModel? other;
    if (json['other_users'] is List && (json['other_users'] as List).isNotEmpty) {
      final firstOther = (json['other_users'] as List).first;
      if (firstOther is Map<String, dynamic>) {
        other = UserModel.fromJson(firstOther);
      }
    } else if (json['otherUser'] is Map<String, dynamic>) {
      other = UserModel.fromJson(json['otherUser']);
    }

    final displayName = other?.name.isNotEmpty == true ? other!.name : (json['name'] ?? 'Chat');

    String avatarUrl = '';
    if (other?.profileImage != null && other!.profileImage!.isNotEmpty) {
      avatarUrl = ApiConstants.formatMediaUrl(other.profileImage);
    } else if (json['avatar'] != null && json['avatar'].toString().isNotEmpty) {
      avatarUrl = ApiConstants.formatMediaUrl(json['avatar'].toString());
    } else if (other != null) {
      avatarUrl = 'https://i.pravatar.cc/150?u=${other.id}';
    } else {
      avatarUrl = 'https://i.pravatar.cc/150?u=${json['id']}';
    }

    String formattedTime = '';
    final rawTime = json['last_message_time'] ?? json['time'];
    if (rawTime != null && rawTime.toString().isNotEmpty) {
      final parsedDate = DateTime.tryParse(rawTime.toString())?.toLocal();
      if (parsedDate != null) {
        formattedTime = DateFormat('h:mm a').format(parsedDate);
      } else {
        formattedTime = rawTime.toString();
      }
    }

    List<MessageModel> parsedMessages = [];
    if (json['messages'] is List) {
      parsedMessages = (json['messages'] as List)
          .map((m) => MessageModel.fromJson(m is Map<String, dynamic> ? m : {}))
          .toList();
    }

    return ChatModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: displayName,
      otherUser: other,
      message: json['last_message'] ?? json['message'] ?? 'No messages yet',
      time: formattedTime,
      unread: json['unread_count'] ?? json['unread'] ?? 0,
      avatar: avatarUrl,
      isTyping: json['isTyping'] == true,
      messages: parsedMessages,
    );
  }

  ChatModel copyWith({
    int? id,
    String? name,
    UserModel? otherUser,
    String? message,
    String? time,
    int? unread,
    String? avatar,
    bool? isTyping,
    List<MessageModel>? messages,
  }) {
    return ChatModel(
      id: id ?? this.id,
      name: name ?? this.name,
      otherUser: otherUser ?? this.otherUser,
      message: message ?? this.message,
      time: time ?? this.time,
      unread: unread ?? this.unread,
      avatar: avatar ?? this.avatar,
      isTyping: isTyping ?? this.isTyping,
      messages: messages ?? this.messages,
    );
  }
}
