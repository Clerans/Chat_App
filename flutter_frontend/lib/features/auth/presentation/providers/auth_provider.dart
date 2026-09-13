import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_frontend/core/network/api_client.dart';
import 'package:flutter_frontend/core/network/socket_service.dart';
import 'package:flutter_frontend/core/storage/secure_storage_service.dart';
import 'package:flutter_frontend/features/auth/data/models/user_model.dart';
import 'package:flutter_frontend/features/auth/data/repositories/auth_repository.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = true,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository = AuthRepository();
  final ApiClient _apiClient = ApiClient();
  final SocketService _socketService = SocketService();

  AuthNotifier() : super(const AuthState()) {
    bootstrap();
  }

  Future<void> bootstrap() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = await SecureStorageService.getItem('userToken');
      final userDataStr = await SecureStorageService.getItem('userData');

      if (token != null && token.isNotEmpty && userDataStr != null && userDataStr.isNotEmpty) {
        _apiClient.setAuthToken(token);
        final userMap = jsonDecode(userDataStr) as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap);
        _socketService.connect(userId: user.id);
        state = state.copyWith(user: user, isLoading: false);
        return;
      }
    } catch (e) {
      debugPrint('Error bootstrapping auth: $e');
    }
    state = state.copyWith(isLoading: false, clearUser: true);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.login(email, password);
      final token = result['token'] as String;
      final user = result['user'] as UserModel;

      _apiClient.setAuthToken(token);
      await SecureStorageService.setItem('userToken', token);
      await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));

      _socketService.connect(userId: user.id);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      debugPrint('Login failed: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Login failed. Please check your credentials.',
      );
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.register(name, email, password);
      final token = result['token'] as String;
      final user = result['user'] as UserModel;

      _apiClient.setAuthToken(token);
      await SecureStorageService.setItem('userToken', token);
      await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));

      _socketService.connect(userId: user.id);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      debugPrint('Registration failed: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> sendOtp(String email) async {
    try {
      await _repository.sendOtp(email);
      return true;
    } catch (e) {
      debugPrint('Send OTP failed: $e');
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String code) async {
    try {
      return await _repository.verifyOtp(email, code);
    } catch (e) {
      debugPrint('Verify OTP failed: $e');
      return false;
    }
  }

  Future<bool> updateProfile({String? name, String? imagePath}) async {
    try {
      final updatedUser = await _repository.updateProfile(name: name, imagePath: imagePath);
      await SecureStorageService.setItem('userData', jsonEncode(updatedUser.toJson()));
      state = state.copyWith(user: updatedUser);
      return true;
    } catch (e) {
      debugPrint('Update profile failed: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _socketService.disconnect();
    _apiClient.clearAuthToken();
    await SecureStorageService.deleteItem('userToken');
    await SecureStorageService.deleteItem('userData');
    state = const AuthState(isLoading: false, clearUser: true);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
