import 'package:intl/intl.dart';
import '../../../../core/constants/api_constants.dart';

class MessageModel {
  final int id;
  final int chatId;
  final int senderId;
  final String content;
  final String messageType;
  final String? fileUrl;
  final bool isRead;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.messageType = 'text',
    this.fileUrl,
    this.isRead = false,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    final rawDate = json['created_at'] ?? json['createdAt'] ?? json['timestamp'];
    if (rawDate != null) {
      parsedDate = DateTime.tryParse(rawDate.toString())?.toLocal() ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final rawFileUrl = json['file_url'] ?? json['fileUrl'];
    final rawType = json['message_type'] ?? json['messageType'] ?? (rawFileUrl != null ? 'image' : 'text');

    return MessageModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      chatId: json['chat_id'] is int
          ? json['chat_id']
          : (json['chatId'] is int
              ? json['chatId']
              : int.tryParse((json['chat_id'] ?? json['chatId'] ?? '0').toString()) ?? 0),
      senderId: json['sender_id'] is int
          ? json['sender_id']
          : (json['senderId'] is int
              ? json['senderId']
              : int.tryParse((json['sender_id'] ?? json['senderId'] ?? '0').toString()) ?? 0),
      content: (json['content'] ?? json['text'] ?? '').toString(),
      messageType: rawType.toString(),
      fileUrl: rawFileUrl != null ? ApiConstants.formatMediaUrl(rawFileUrl.toString()) : null,
      isRead: json['is_read'] == true || json['isRead'] == true || json['status'] == 'read',
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chat_id': chatId,
      'sender_id': senderId,
      'content': content,
      'message_type': messageType,
      'file_url': fileUrl,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get formattedTime {
    return DateFormat('h:mm a').format(createdAt).toLowerCase();
  }

  bool get isImage => messageType == 'image' && fileUrl != null && fileUrl!.isNotEmpty;
}
