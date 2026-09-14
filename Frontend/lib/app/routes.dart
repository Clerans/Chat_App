import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/email_verification_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/otp_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/calls/presentation/screens/call_screen.dart';
import '../features/chat/presentation/screens/chat_screen.dart';
import '../features/navigation/presentation/screens/main_tab_screen.dart';
import '../features/profile/presentation/screens/settings_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/email-verify',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return EmailVerificationScreen(
          email: extra['email'] ?? '',
        );
      },
    ),
    GoRoute(
      path: '/otp',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return OTPScreen(
          phoneNumber: extra['phoneNumber'] ?? '',
          name: extra['name'],
          isRegister: extra['isRegister'] == true,
        );
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainTabScreen(),
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final rawId = extra['chatId'];
        final chatId = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '0') ?? 0;
        return ChatScreen(
          chatId: chatId,
          name: extra['name'] ?? 'Chat',
          avatar: extra['avatar'] ?? '',
        );
      },
    ),
    GoRoute(
      path: '/call',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return CallScreen(
          name: extra['name'] ?? 'Contact',
          avatar: extra['avatar'] ?? '',
          type: extra['type'] ?? 'audio',
        );
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
