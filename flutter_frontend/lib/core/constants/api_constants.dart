import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // Default server port
  static const int port = 5001;

  // Development host IPs
  // 10.0.2.2 is the Android Emulator loopback alias to host machine localhost
  static const String emulatorHost = '10.0.2.2';
  static const String defaultLanIp = '192.168.8.109';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$port';
    }

    if (Platform.isAndroid) {
      // 10.0.2.2 connects directly to host machine localhost:5001 from Android Emulator
      return 'http://$emulatorHost:$port';
    } else if (Platform.isIOS) {
      return 'http://localhost:$port';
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
