import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../providers/auth_provider.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String email;

  const EmailVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  ConsumerState<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends ConsumerState<EmailVerificationScreen> {
  Timer? _autoCheckTimer;
  Timer? _resendTimer;
  int _resendCountdown = 60;
  bool _isChecking = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _startAutoCheck();
  }

  void _startAutoCheck() {
    _autoCheckTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      final isVerified = await ref.read(authProvider.notifier).checkEmailVerified();
      if (isVerified && mounted) {
        _autoCheckTimer?.cancel();
        context.go('/home');
      }
    });
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendCountdown = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _autoCheckTimer?.cancel();
    _resendTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleManualCheck() async {
    setState(() => _isChecking = true);
    final isVerified = await ref.read(authProvider.notifier).checkEmailVerified();
    setState(() => _isChecking = false);

    if (isVerified && mounted) {
      context.go('/home');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your email is not verified yet. Please check your inbox and click the verification link.'),
          backgroundColor: AppColors.darkDanger,
        ),
      );
    }
  }

  Future<void> _handleResend() async {
    if (_resendCountdown > 0 || _isResending) return;

    setState(() => _isResending = true);
    final success = await ref.read(authProvider.notifier).resendVerificationEmail();
    setState(() => _isResending = false);

    if (success && mounted) {
      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A fresh verification link has been sent to your email.'),
        ),
      );
    } else if (mounted) {
      final err = ref.read(authProvider).errorMessage ?? 'Failed to resend email. Please try again later.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.darkDanger,
        ),
      );
    }
  }

  Future<void> _handleSignOut() async {
    _autoCheckTimer?.cancel();
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
          onPressed: _handleSignOut,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.xl),
              // Email envelope icon with glow
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.darkPrimary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkPrimary.withValues(alpha: 0.25),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.mark_email_unread_outlined,
                    color: AppColors.darkPrimary,
                    size: 44,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              const Text(
                'Verify Your Email',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: AppTypography.sizeXl,
                  fontWeight: AppTypography.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeM,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: 'We sent a verification link to:\n'),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    const TextSpan(
                      text: '\n\nPlease tap the link in the email to activate your account.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Manual verification button
              CustomButton(
                title: _isChecking ? 'Checking status...' : 'I Have Verified My Email',
                isLoading: _isChecking,
                onPressed: _handleManualCheck,
              ),
              const SizedBox(height: AppSpacing.l),

              // Resend countdown action
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _resendCountdown > 0
                        ? 'Resend email in ${_resendCountdown}s'
                        : "Didn't get the email? ",
                    style: const TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: AppTypography.sizeS,
                    ),
                  ),
                  if (_resendCountdown == 0)
                    GestureDetector(
                      onTap: _isResending ? null : _handleResend,
                      child: Text(
                        _isResending ? 'Sending...' : 'Resend Link',
                        style: const TextStyle(
                          color: AppColors.darkPrimary,
                          fontSize: AppTypography.sizeS,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Change email / back to login
              TextButton(
                onPressed: _handleSignOut,
                child: const Text(
                  'Wrong email? Use a different account',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeS,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
            ],
          ),
        ),
      ),
    );
  }
}
