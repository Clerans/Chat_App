import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<ChatModel>> getUserChats() async {
    final response = await _apiClient.dio.get(ApiConstants.chats);
    final List list = response.data is List ? response.data : [];
    return list.map((item) => ChatModel.fromJson(item is Map<String, dynamic> ? item : {})).toList();
  }

  Future<ChatModel> createChat(int userId) async {
    final response = await _apiClient.dio.post(
      ApiConstants.chats,
      data: {'userId': userId},
    );
    return ChatModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<MessageModel>> getMessages(int chatId) async {
    final response = await _apiClient.dio.get(ApiConstants.getMessages(chatId));
    final List list = response.data is List ? response.data : [];
    return list.map((item) => MessageModel.fromJson(item is Map<String, dynamic> ? item : {})).toList();
  }

  Future<MessageModel> sendTextMessage(int chatId, String content) async {
    final response = await _apiClient.dio.post(
      ApiConstants.messages,
      data: {
        'chatId': chatId,
        'content': content,
        'messageType': 'text',
      },
    );
    return MessageModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<MessageModel> sendFileMessage(int chatId, String filePath) async {
    final fileName = filePath.split(Platform.pathSeparator).last;
    final extension = fileName.split('.').last.toLowerCase();
    final mimeType = (extension == 'jpg' || extension == 'jpeg') ? 'jpeg' : 'png';

    final formData = FormData.fromMap({
      'chatId': chatId,
      'messageType': 'image',
      'file': await MultipartFile.fromFile(
        filePath,
        filename: fileName,
        contentType: DioMediaType('image', mimeType),
      ),
    });

    final response = await _apiClient.dio.post(
      ApiConstants.messages,
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
    );

    return MessageModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> markAsRead(int chatId) async {
    await _apiClient.dio.put(ApiConstants.markMessagesAsRead(chatId));
  }
}
