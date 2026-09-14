import '../../../../core/constants/api_constants.dart';

class MessageModel {
  final int id;
  final int chatId;
  final int senderId;
  final String content;
  final String messageType; // 'text', 'image', 'audio', 'video', 'file'
  final String? fileUrl;
  final String status; // 'sending', 'sent', 'delivered', 'read', 'failed'
  final bool isRead;
  final DateTime createdAt;
  final String? tempId;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.messageType = 'text',
    this.fileUrl,
    this.status = 'sent',
    this.isRead = false,
    required this.createdAt,
    this.tempId,
  });

  bool get isImage => messageType == 'image' || (fileUrl != null && fileUrl!.isNotEmpty);
  bool get isSending => status == 'sending';
  bool get isSent => status == 'sent';
  bool get isDelivered => status == 'delivered';
  bool get isFailed => status == 'failed';

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'];
    DateTime parsedDate;
    if (rawCreatedAt is String) {
      parsedDate = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final readVal = json['is_read'];
    final bool parsedIsRead = readVal == true || readVal == 1 || readVal == 'true';
    final rawStatus = json['status']?.toString();
    final resolvedStatus = rawStatus ?? (parsedIsRead ? 'read' : 'sent');

    return MessageModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      chatId: json['chat_id'] is int ? json['chat_id'] : int.tryParse(json['chat_id']?.toString() ?? '0') ?? 0,
      senderId: json['sender_id'] is int ? json['sender_id'] : int.tryParse(json['sender_id']?.toString() ?? '0') ?? 0,
      content: json['content']?.toString() ?? '',
      messageType: json['message_type']?.toString() ?? 'text',
      fileUrl: json['file_url']?.toString(),
      status: resolvedStatus,
      isRead: parsedIsRead,
      createdAt: parsedDate,
      tempId: json['tempId']?.toString(),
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
      'status': status,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'tempId': tempId,
    };
  }

  MessageModel copyWith({
    int? id,
    int? chatId,
    int? senderId,
    String? content,
    String? messageType,
    String? fileUrl,
    String? status,
    bool? isRead,
    DateTime? createdAt,
    String? tempId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      fileUrl: fileUrl ?? this.fileUrl,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      tempId: tempId ?? this.tempId,
    );
  }

  String? get formattedMediaUrl {
    if (fileUrl == null || fileUrl!.isEmpty) return null;
    return ApiConstants.formatMediaUrl(fileUrl);
  }
}
