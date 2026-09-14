import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_frontend/core/network/api_client.dart';
import 'package:flutter_frontend/core/network/socket_service.dart';
import 'package:flutter_frontend/core/storage/secure_storage_service.dart';
import 'package:flutter_frontend/features/auth/data/models/user_model.dart';
import 'package:flutter_frontend/features/auth/data/repositories/auth_repository.dart';

enum AuthStatus {
  unknown,
  initializing,
  unauthenticated,
  authenticating,
  authenticated,
  emailVerificationRequired,
  sessionExpired,
}

class AuthState {
  final UserModel? user;
  final AuthStatus status;
  final bool isLoading;
  final String? errorMessage;
  final String? verificationId;
  final int? resendToken;
  final String? pendingPhoneNumber;
  final String? pendingEmail;

  const AuthState({
    this.user,
    this.status = AuthStatus.initializing,
    this.isLoading = true,
    this.errorMessage,
    this.verificationId,
    this.resendToken,
    this.pendingPhoneNumber,
    this.pendingEmail,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isEmailVerificationRequired => status == AuthStatus.emailVerificationRequired;

  AuthState copyWith({
    UserModel? user,
    AuthStatus? status,
    bool? isLoading,
    String? errorMessage,
    String? verificationId,
    int? resendToken,
    String? pendingPhoneNumber,
    String? pendingEmail,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      status: status ?? (clearUser ? AuthStatus.unauthenticated : (user != null ? AuthStatus.authenticated : this.status)),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      pendingPhoneNumber: pendingPhoneNumber ?? this.pendingPhoneNumber,
      pendingEmail: pendingEmail ?? this.pendingEmail,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository = AuthRepository();
  final ApiClient _apiClient = ApiClient();
  final SocketService _socketService = SocketService();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthNotifier() : super(const AuthState()) {
    bootstrap();
  }

  Future<void> bootstrap() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser != null) {
        final token = await fbUser.getIdToken();
        _apiClient.setAuthToken(token);

        try {
          final user = await _repository.getCurrentUser();
          await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
          await _socketService.connect(authToken: token);
          state = state.copyWith(user: user, isLoading: false);
          return;
        } catch (backendErr) {
          debugPrint('Backend fetch failed during bootstrap, attempting sync: $backendErr');
          final user = await _repository.syncUserWithBackend(
            name: fbUser.displayName ?? (fbUser.phoneNumber != null ? 'User ${fbUser.phoneNumber!.substring(fbUser.phoneNumber!.length - 4)}' : (fbUser.email ?? 'User')),
            phoneNumber: fbUser.phoneNumber,
            email: fbUser.email,
          );
          await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
          await _socketService.connect(authToken: token);
          state = state.copyWith(user: user, isLoading: false);
          return;
        }
      }

      // Check cached local fallback if offline
      final userDataStr = await SecureStorageService.getItem('userData');
      if (userDataStr != null && userDataStr.isNotEmpty) {
        final userMap = jsonDecode(userDataStr) as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap);
        state = state.copyWith(user: user, isLoading: false);
        return;
      }
    } catch (e) {
      debugPrint('Error bootstrapping auth: $e');
    }

    state = state.copyWith(isLoading: false, clearUser: true);
  }

  /// Register with Email & Password
  Future<bool> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final fbUser = userCredential.user;
      if (fbUser == null) {
        throw Exception('User creation failed');
      }

      await fbUser.updateDisplayName(name.trim());

      try {
        await fbUser.sendEmailVerification();
      } catch (e) {
        debugPrint('⚠️ [FirebaseAuth] Failed sending verification email: $e');
      }

      final token = await fbUser.getIdToken();
      _apiClient.setAuthToken(token);

      final user = await _repository.syncUserWithBackend(
        name: name.trim(),
        email: email.trim(),
      );

      await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
      await _socketService.connect(authToken: token);

      state = state.copyWith(
        user: user,
        pendingEmail: email.trim(),
        isLoading: false,
        clearError: true,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ [FirebaseAuth] Register with Email failed: ${e.code} - ${e.message}');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapFirebaseAuthError(e.code, e.message),
      );
      return false;
    } catch (e) {
      debugPrint('Unexpected error in registerWithEmail: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please try again.',
      );
      return false;
    }
  }

  /// Log in with Email & Password
  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final fbUser = userCredential.user;
      if (fbUser == null) {
        throw Exception('User sign in failed');
      }

      final token = await fbUser.getIdToken();
      _apiClient.setAuthToken(token);

      final user = await _repository.syncUserWithBackend(
        name: fbUser.displayName ?? email.split('@').first,
        email: fbUser.email ?? email.trim(),
      );

      await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
      await _socketService.connect(authToken: token);

      state = state.copyWith(
        user: user,
        pendingEmail: email.trim(),
        isLoading: false,
        clearError: true,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ [FirebaseAuth] Login with Email failed: ${e.code} - ${e.message}');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapFirebaseAuthError(e.code, e.message),
      );
      return false;
    } catch (e) {
      debugPrint('Unexpected error in loginWithEmail: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Login failed. Please check your credentials.',
      );
      return false;
    }
  }

  /// Send Password Reset Email
  Future<bool> sendPasswordResetEmail(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ [FirebaseAuth] Password reset failed: ${e.code}');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapFirebaseAuthError(e.code, e.message),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to send password reset email.',
      );
      return false;
    }
  }

  /// Check if Current Email is Verified
  Future<bool> checkEmailVerified() async {
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser != null) {
        await fbUser.reload();
        return _firebaseAuth.currentUser?.emailVerified ?? false;
      }
    } catch (e) {
      debugPrint('Error checking email verification: $e');
    }
    return false;
  }

  /// Resend Verification Email
  Future<bool> resendVerificationEmail() async {
    try {
      final fbUser = _firebaseAuth.currentUser;
      if (fbUser != null) {
        await fbUser.sendEmailVerification();
        return true;
      }
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(errorMessage: _mapFirebaseAuthError(e.code, e.message));
    } catch (e) {
      debugPrint('Error resending email verification: $e');
    }
    return false;
  }

  /// Initiate Firebase Phone OTP Verification
  Future<bool> sendPhoneOtp(String rawPhoneNumber) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final completer = Completer<bool>();

    // Normalize phone number (E.164 format)
    String phone = rawPhoneNumber.trim();
    if (!phone.startsWith('+')) {
      phone = '+$phone';
    }

    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        forceResendingToken: state.resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('🎉 [FirebaseAuth] Instant auto-verification completed');
          try {
            final userCredential = await _firebaseAuth.signInWithCredential(credential);
            final fbUser = userCredential.user;
            if (fbUser != null) {
              final token = await fbUser.getIdToken();
              _apiClient.setAuthToken(token);
              final user = await _repository.syncUserWithBackend(
                phoneNumber: fbUser.phoneNumber,
                name: fbUser.displayName ?? 'User',
              );
              await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
              await _socketService.connect(authToken: token);
              state = state.copyWith(user: user, isLoading: false);
            }
          } catch (e) {
            debugPrint('Error completing instant verification: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ [FirebaseAuth] Phone verification failed: ${e.code} - ${e.message}');
          final mappedError = _mapFirebaseAuthError(e.code, e.message);
          state = state.copyWith(isLoading: false, errorMessage: mappedError);
          if (!completer.isCompleted) completer.complete(false);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('📲 [FirebaseAuth] Code sent to $phone. Verification ID: $verificationId');
          state = state.copyWith(
            isLoading: false,
            verificationId: verificationId,
            resendToken: resendToken,
            pendingPhoneNumber: phone,
          );
          if (!completer.isCompleted) completer.complete(true);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          state = state.copyWith(verificationId: verificationId);
        },
      );
    } catch (e) {
      debugPrint('Unexpected error in sendPhoneOtp: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to send SMS code. Please check your phone number.',
      );
      if (!completer.isCompleted) completer.complete(false);
    }

    return completer.future;
  }

  /// Verify OTP code and complete sign in / registration
  Future<bool> verifyOtpAndLogin({
    required String smsCode,
    String? displayName,
    bool isRegister = false,
  }) async {
    final verificationId = state.verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      state = state.copyWith(errorMessage: 'Verification session expired. Please request a new code.');
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final fbUser = userCredential.user;

      if (fbUser == null) {
        throw Exception('Firebase user is null after sign in');
      }

      final isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;

      // Strict Anti-Accidental-Registration Safeguard for Login Flow
      if (!isRegister && isNewUser) {
        debugPrint('⛔ [Auth] New user detected during Login flow. Rejecting login.');
        await _firebaseAuth.signOut();
        state = state.copyWith(
          isLoading: false,
          status: AuthStatus.unauthenticated,
          clearUser: true,
          errorMessage: 'No account exists for this phone number. Please create an account first.',
        );
        return false;
      }

      if (displayName != null && displayName.isNotEmpty) {
        await fbUser.updateDisplayName(displayName);
      }

      final token = await fbUser.getIdToken();
      _apiClient.setAuthToken(token);

      final user = await _repository.syncUserWithBackend(
        name: displayName ?? fbUser.displayName ?? (fbUser.phoneNumber != null ? 'User ${fbUser.phoneNumber!.substring(fbUser.phoneNumber!.length - 4)}' : (fbUser.email ?? 'User')),
        phoneNumber: fbUser.phoneNumber,
        email: fbUser.email,
      );

      await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
      await _socketService.connect(authToken: token);

      state = state.copyWith(
        user: user,
        status: AuthStatus.authenticated,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ [FirebaseAuth] Verify OTP failed: ${e.code}');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapFirebaseAuthError(e.code, e.message),
      );
      return false;
    } catch (e) {
      debugPrint('Unexpected error in verifyOtpAndLogin: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Verification failed. Please try again.',
      );
      return false;
    }
  }

  /// Sign in with Google (Gmail)
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // Sign in cancelled by user
        state = state.copyWith(isLoading: false);
        return false;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);
      final fbUser = userCredential.user;

      if (fbUser == null) {
        throw Exception('Firebase user is null after Google sign in');
      }

      final token = await fbUser.getIdToken();
      _apiClient.setAuthToken(token);

      final user = await _repository.syncUserWithBackend(
        name: fbUser.displayName ?? googleUser.displayName ?? 'Google User',
        email: fbUser.email ?? googleUser.email,
        phoneNumber: fbUser.phoneNumber,
      );

      await SecureStorageService.setItem('userData', jsonEncode(user.toJson()));
      await _socketService.connect(authToken: token);

      state = state.copyWith(
        user: user,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ [FirebaseAuth] Google sign in failed: ${e.code}');
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapFirebaseAuthError(e.code, e.message),
      );
      return false;
    } catch (e) {
      debugPrint('Unexpected error in signInWithGoogle: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Google sign-in failed. Please try again.',
      );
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
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Error signing out from Firebase/Google: $e');
    }
    await SecureStorageService.clearAll();
    state = const AuthState(isLoading: false);
  }

  String _mapFirebaseAuthError(String code, String? fallbackMessage) {
    switch (code) {
      // Email & Password errors
      case 'email-already-in-use':
        return 'This email address is already registered. Please log in instead.';
      case 'invalid-credential':
      case 'wrong-password':
        return 'That email or password is incorrect. Please check and try again.';
      case 'user-not-found':
        return 'No account exists with this email. Please create an account first.';
      case 'weak-password':
        return 'The password provided is too weak. Please use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'operation-not-allowed':
        return 'This authentication method is currently not enabled.';

      // Phone OTP errors
      case 'invalid-verification-code':
        return 'That verification code is incorrect. Please check and re-enter.';
      case 'session-expired':
        return 'That verification code has expired. Please request a new code.';
      case 'invalid-phone-number':
        return 'Please enter a valid international phone number format (e.g. +1 555 123 4567).';
      case 'quota-exceeded':
        return 'SMS quota exceeded for today. Please try again later or use Email/Google.';

      // General errors
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment before trying again.';
      case 'network-request-failed':
        return 'Something went wrong. Please check your internet connection and try again.';
      default:
        return fallbackMessage ?? 'An authentication error occurred. Please try again.';
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
