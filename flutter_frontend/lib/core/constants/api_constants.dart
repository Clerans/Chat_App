import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // Default server port
  static const int port = 5001;

  // Primary development LAN IP from React Native project
  static const String defaultLanIp = '10.160.0.154';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$port';
    }

    if (Platform.isAndroid) {
      // In React Native: uses 10.160.0.154 for physical device and default
      return 'http://$defaultLanIp:$port';
    } else if (Platform.isIOS) {
      return 'http://$defaultLanIp:$port';
    } else {
      return 'http://localhost:$port';
    }
  }

  static String get apiBaseUrl => '$baseUrl/api';

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String users = '/auth/users';
  static const String profile = '/auth/profile';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';

  // Chat & Message Endpoints
  static const String chats = '/chats';
  static const String messages = '/messages';
  static String getMessages(int chatId) => '/messages/$chatId';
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
