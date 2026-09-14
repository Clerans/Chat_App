import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_frontend/features/auth/data/models/user_model.dart';
import 'package:flutter_frontend/features/chat/data/models/chat_model.dart';
import 'package:flutter_frontend/features/chat/data/models/message_model.dart';
import 'package:flutter_frontend/features/calls/presentation/models/call_model.dart';

void main() {
  group('Data Models Tests', () {
    test('UserModel fromJson and toJson serialization with firebase_uid and phone_number', () {
      final json = {
        'id': 1,
        'firebase_uid': 'fb_123456',
        'phone_number': '+15551234567',
        'name': 'John Doe',
        'email': 'john@example.com',
        'profile_image': '/uploads/avatar.png',
        'created_at': '2026-09-13T10:00:00.000Z',
      };

      final user = UserModel.fromJson(json);
      expect(user.id, 1);
      expect(user.firebaseUid, 'fb_123456');
      expect(user.phoneNumber, '+15551234567');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
      expect(user.profileImage, '/uploads/avatar.png');
      expect(user.avatarUrl.contains('/uploads/avatar.png'), true);

      final outJson = user.toJson();
      expect(outJson['name'], 'John Doe');
      expect(outJson['firebase_uid'], 'fb_123456');
      expect(outJson['phone_number'], '+15551234567');
    });

    test('MessageModel fromJson handles status, text and image messages', () {
      final textMsgJson = {
        'id': 101,
        'chat_id': 5,
        'sender_id': 1,
        'content': 'Hello world',
        'message_type': 'text',
        'file_url': null,
        'status': 'read',
        'is_read': true,
        'created_at': '2026-09-13T12:00:00.000Z',
        'tempId': 'temp_123',
      };

      final textMsg = MessageModel.fromJson(textMsgJson);
      expect(textMsg.id, 101);
      expect(textMsg.chatId, 5);
      expect(textMsg.content, 'Hello world');
      expect(textMsg.isRead, true);
      expect(textMsg.status, 'read');
      expect(textMsg.isImage, false);
      expect(textMsg.tempId, 'temp_123');

      final imageMsgJson = {
        'id': 102,
        'chat_id': 5,
        'sender_id': 2,
        'content': '',
        'message_type': 'image',
        'file_url': '/uploads/photo.jpg',
        'status': 'delivered',
        'is_read': false,
        'created_at': '2026-09-13T12:05:00.000Z',
      };

      final imageMsg = MessageModel.fromJson(imageMsgJson);
      expect(imageMsg.isImage, true);
      expect(imageMsg.isDelivered, true);
      expect(imageMsg.fileUrl?.contains('/uploads/photo.jpg'), true);
    });

    test('ChatModel fromJson parses other_users list and formats avatar', () {
      final chatJson = {
        'id': 10,
        'other_users': [
          {
            'id': 2,
            'name': 'Alice Johnson',
            'profile_image': null,
          }
        ],
        'last_message': 'Hey there!',
        'last_message_time': '2026-09-13T12:00:00.000Z',
        'unread_count': 3,
      };

      final chat = ChatModel.fromJson(chatJson);
      expect(chat.id, 10);
      expect(chat.name, 'Alice Johnson');
      expect(chat.message, 'Hey there!');
      expect(chat.unread, 3);
      expect(chat.avatar.isNotEmpty, true);
    });

    test('CallModel serialization', () {
      final json = {
        'id': 'call_1',
        'name': 'Jane Cooper',
        'status': 'outgoing',
        'time': '10:30 AM',
        'type': 'audio',
        'avatar': 'https://example.com/avatar.jpg',
      };
      final call = CallModel.fromJson(json);
      expect(call.id, 'call_1');
      expect(call.name, 'Jane Cooper');
      expect(call.type, 'audio');
    });
  });
}
