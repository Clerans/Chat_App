import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

class ApiClient {
  late final Dio dio;
  String? _authToken;

  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Priority 1: explicitly stored token; Priority 2: live Firebase ID Token
          String? token = _authToken;
          if (token == null || token.isEmpty) {
            try {
              token = await FirebaseAuth.instance.currentUser?.getIdToken();
            } catch (e) {
              debugPrint('⚠️ [ApiClient] Failed getting live Firebase token: $e');
            }
          }

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = token.startsWith('Bearer ') ? token : 'Bearer $token';
          }

          if (kDebugMode) {
            debugPrint('🌐 [API Request] ${options.method} ${options.uri}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint('✅ [API Response] ${response.statusCode} from ${response.requestOptions.uri}');
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          if (kDebugMode) {
            debugPrint('❌ [API Error] ${e.response?.statusCode}: ${e.response?.data ?? e.message}');
          }
          return handler.next(e);
        },
      ),
    );
  }

  void setAuthToken(String? token) {
    _authToken = token;
  }

  String? get authToken => _authToken;

  void clearAuthToken() {
    _authToken = null;
  }
}
