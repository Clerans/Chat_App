import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../constants/api_constants.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  socket_io.Socket? _socket;
  bool _isConnected = false;

  SocketService._internal();

  bool get isConnected => _isConnected;

  Future<void> connect({String? authToken}) async {
    if (_socket != null && _isConnected) return;

    try {
      String? token = authToken;
      if (token == null || token.isEmpty) {
        try {
          token = await FirebaseAuth.instance.currentUser?.getIdToken();
        } catch (e) {
          debugPrint('⚠️ [SocketService] Could not get live Firebase token: $e');
        }
      }

      final optionsBuilder = socket_io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(2000)
          .disableAutoConnect();

      if (token != null && token.isNotEmpty) {
        optionsBuilder.setAuth({'token': token});
      }

      _socket = socket_io.io(ApiConstants.baseUrl, optionsBuilder.build());

      _socket?.onConnect((_) {
        _isConnected = true;
        debugPrint('🟢 [SocketService] Connected successfully: ${_socket?.id}');
      });

      _socket?.onDisconnect((_) {
        _isConnected = false;
        debugPrint('🔴 [SocketService] Disconnected from realtime gateway');
      });

      _socket?.onConnectError((err) {
        _isConnected = false;
        debugPrint('⚠️ [SocketService] Connect Error: $err');
      });

      _socket?.onError((err) {
        debugPrint('❌ [SocketService] General Error: $err');
      });

      _socket?.connect();
    } catch (e) {
      debugPrint('❌ [SocketService] Init error: $e');
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
  }

  void joinChat(int chatId, {Function(dynamic)? onAck}) {
    if (_socket == null) return;
    _socket?.emitWithAck('join_chat', {'chatId': chatId}, ack: onAck);
    debugPrint('➡️ [SocketService] Join requested for chat: $chatId');
  }

  void leaveChat(int chatId) {
    if (_socket == null) return;
    _socket?.emit('leave_chat', chatId);
    debugPrint('⬅️ [SocketService] Left chat: $chatId');
  }

  void sendMessage(Map<String, dynamic> messageData, {Function(dynamic)? onAck}) {
    if (_socket == null) return;
    _socket?.emitWithAck('send_message', messageData, ack: onAck);
    debugPrint('➡️ [SocketService] Emitted send_message with ack');
  }

  void emitTypingStarted(int chatId) {
    if (_socket == null) return;
    _socket?.emit('typing_started', chatId);
  }

  void emitTypingStopped(int chatId) {
    if (_socket == null) return;
    _socket?.emit('typing_stopped', chatId);
  }

  void emitMarkRead(int chatId) {
    if (_socket == null) return;
    _socket?.emit('mark_read', {'chatId': chatId});
  }

  // Listener registrations
  void onReceiveMessage(void Function(dynamic message) callback) {
    _socket?.off('receive_message');
    _socket?.on('receive_message', (data) {
      debugPrint('📩 [SocketService] Received receive_message: $data');
      callback(data);
    });
  }

  void onTypingStarted(void Function(dynamic data) callback) {
    _socket?.off('typing_started');
    _socket?.on('typing_started', (data) {
      callback(data);
    });
  }

  void onTypingStopped(void Function(dynamic data) callback) {
    _socket?.off('typing_stopped');
    _socket?.on('typing_stopped', (data) {
      callback(data);
    });
  }

  void onMessagesRead(void Function(dynamic data) callback) {
    _socket?.off('messages_read');
    _socket?.on('messages_read', (data) {
      callback(data);
    });
  }

  void onUserOnline(void Function(dynamic data) callback) {
    _socket?.off('user_online');
    _socket?.on('user_online', (data) {
      callback(data);
    });
  }

  void onUserOffline(void Function(dynamic data) callback) {
    _socket?.off('user_offline');
    _socket?.on('user_offline', (data) {
      callback(data);
    });
  }

  void offAllListeners() {
    _socket?.off('receive_message');
    _socket?.off('typing_started');
    _socket?.off('typing_stopped');
    _socket?.off('messages_read');
    _socket?.off('user_online');
    _socket?.off('user_offline');
  }
}
