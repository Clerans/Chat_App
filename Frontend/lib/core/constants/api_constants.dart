import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // Production Deployed Backend
  static const String liveServerUrl = 'https://chat-app-4aeu.onrender.com';
  static const bool useLiveServer = true;

  // Default local server port & host IPs for development
  static const int port = 5001;
  static const String emulatorHost = '10.0.2.2';
  static const String defaultLanIp = '192.168.8.109';

  static String get baseUrl {
    if (useLiveServer) {
      return liveServerUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:$port';
    }

    if (Platform.isAndroid) {
      return 'http://$emulatorHost:$port';
    } else if (Platform.isIOS) {
      return 'http://localhost:$port';
    } else {
      return 'http://localhost:$port';
    }
  }

  static String get apiBaseUrl => '$baseUrl/api';

  // Auth & User Endpoints
  static const String syncUser = '/auth/sync';
  static const String me = '/auth/me';
  static const String users = '/auth/users';
  static const String profile = '/auth/profile';

  // Chat & Message Endpoints
  static const String chats = '/chats';
  static const String messages = '/messages';
  static String getMessages(int chatId, {String? before, int limit = 30}) {
    String url = '/messages/$chatId?limit=$limit';
    if (before != null && before.isNotEmpty) {
      url += '&before=${Uri.encodeComponent(before)}';
    }
    return url;
  }

  static String markMessagesAsRead(int chatId) => '/messages/read/$chatId';

  // Helper to format full file/avatar URL
  static String formatMediaUrl(String? path) {
    if (path == null || path.isEmpty) {
      return '';
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return '$baseUrl$path';
  }
}
