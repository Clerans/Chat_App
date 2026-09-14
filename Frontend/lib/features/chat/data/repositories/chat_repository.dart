import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<ChatModel>> getUserChats() async {
    final response = await _apiClient.dio.get(ApiConstants.chats);
    if (response.data != null && response.data['chats'] is List) {
      return (response.data['chats'] as List)
          .map((item) => ChatModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getMessages(int chatId, {String? before, int limit = 30}) async {
    final response = await _apiClient.dio.get(
      ApiConstants.getMessages(chatId, before: before, limit: limit),
    );

    if (response.data != null && response.data['messages'] is List) {
      final messages = (response.data['messages'] as List)
          .map((item) => MessageModel.fromJson(item as Map<String, dynamic>))
          .toList();

      final pagination = response.data['pagination'] as Map<String, dynamic>? ?? {};
      final bool hasMore = pagination['hasMore'] == true;
      final String? nextCursor = pagination['nextCursor']?.toString();

      return {
        'messages': messages,
        'hasMore': hasMore,
        'nextCursor': nextCursor,
      };
    }

    return {
      'messages': <MessageModel>[],
      'hasMore': false,
      'nextCursor': null,
    };
  }

  Future<MessageModel> sendTextMessage(int chatId, String content, {String? tempId}) async {
    final response = await _apiClient.dio.post(
      ApiConstants.messages,
      data: {
        'chatId': chatId,
        'content': content,
        'messageType': 'text',
      },
    );

    if (response.data != null && response.data['message'] != null) {
      final json = response.data['message'] as Map<String, dynamic>;
      if (tempId != null) {
        json['tempId'] = tempId;
      }
      return MessageModel.fromJson(json);
    }
    throw Exception('Failed to send text message');
  }

  Future<MessageModel> sendFileMessage(
    int chatId,
    String filePath, {
    String? tempId,
    Function(int sent, int total)? onProgress,
  }) async {
    final fileName = filePath.split('/').last;
    final formData = FormData.fromMap({
      'chatId': chatId,
      'messageType': 'image',
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final response = await _apiClient.dio.post(
      ApiConstants.messages,
      data: formData,
      onSendProgress: onProgress,
    );

    if (response.data != null && response.data['message'] != null) {
      final json = response.data['message'] as Map<String, dynamic>;
      if (tempId != null) {
        json['tempId'] = tempId;
      }
      return MessageModel.fromJson(json);
    }
    throw Exception('Failed to send image message');
  }

  Future<void> markAsRead(int chatId) async {
    await _apiClient.dio.put(ApiConstants.markMessagesAsRead(chatId));
  }

  Future<ChatModel> createChat(int targetUserId) async {
    final response = await _apiClient.dio.post(
      ApiConstants.chats,
      data: {'userId': targetUserId},
    );

    if (response.data != null && response.data['chat'] != null) {
      return ChatModel.fromJson(response.data['chat'] as Map<String, dynamic>);
    }
    throw Exception('Failed to create or fetch conversation');
  }
}
