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

  void connect({int? userId}) {
    if (_socket != null && _isConnected) return;

    try {
      final optionsBuilder = socket_io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect();

      if (userId != null) {
        optionsBuilder.setAuth({'userId': userId});
      }

      _socket = socket_io.io(ApiConstants.baseUrl, optionsBuilder.build());

      _socket?.onConnect((_) {
        _isConnected = true;
        debugPrint('🟢 [SocketService] Connected: ${_socket?.id}');
      });

      _socket?.onDisconnect((_) {
        _isConnected = false;
        debugPrint('🔴 [SocketService] Disconnected');
      });

      _socket?.onConnectError((err) {
        _isConnected = false;
        debugPrint('⚠️ [SocketService] Connect Error: $err');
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

  void joinChat(dynamic chatId) {
    if (_socket == null) return;
    _socket?.emit('join_chat', chatId);
    debugPrint('➡️ [SocketService] Joined chat room: $chatId');
  }

  void sendMessage(Map<String, dynamic> messageData) {
    if (_socket == null) return;
    _socket?.emit('send_message', messageData);
    debugPrint('➡️ [SocketService] Emitted send_message: $messageData');
  }

  void emitTyping(dynamic chatId) {
    if (_socket == null) return;
    _socket?.emit('typing', chatId);
  }

  void emitStopTyping(dynamic chatId) {
    if (_socket == null) return;
    _socket?.emit('stop_typing', chatId);
  }

  void onReceiveMessage(void Function(dynamic message) callback) {
    _socket?.off('receive_message');
    _socket?.on('receive_message', (data) {
      debugPrint('📩 [SocketService] Received receive_message: $data');
      callback(data);
    });
  }

  void onTyping(void Function(dynamic chatId) callback) {
    _socket?.off('typing');
    _socket?.on('typing', (data) {
      callback(data);
    });
  }

  void onStopTyping(void Function(dynamic chatId) callback) {
    _socket?.off('stop_typing');
    _socket?.on('stop_typing', (data) {
      callback(data);
    });
  }

  void offAllListeners() {
    _socket?.off('receive_message');
    _socket?.off('typing');
    _socket?.off('stop_typing');
  }
}
