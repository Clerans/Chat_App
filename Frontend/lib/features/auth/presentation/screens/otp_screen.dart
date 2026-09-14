import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/otp_cell_input.dart';

class OTPScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String? name;
  final bool isRegister;

  const OTPScreen({
    super.key,
    required this.phoneNumber,
    this.name,
    this.isRegister = false,
  });

  @override
  ConsumerState<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends ConsumerState<OTPScreen> {
  String _enteredCode = '';
  bool _isLoading = false;
  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleVerify([String? codeToVerify]) async {
    final code = (codeToVerify ?? _enteredCode).trim();
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the complete 6-digit verification code'),
          backgroundColor: AppColors.darkDanger,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref.read(authProvider.notifier).verifyOtpAndLogin(
          smsCode: code,
          displayName: widget.name,
          isRegister: widget.isRegister,
        );

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.go('/home');
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Verification failed. Please check the code.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.darkDanger,
        ),
      );
    }
  }

  Future<void> _handleResendCode() async {
    if (_countdown > 0 || _isLoading) return;

    setState(() => _isLoading = true);
    final sent = await ref.read(authProvider.notifier).sendPhoneOtp(widget.phoneNumber);
    setState(() => _isLoading = false);

    if (sent && mounted) {
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A fresh 6-digit code has been sent to your phone.'),
        ),
      );
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Failed to resend verification code.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.darkDanger,
        ),
      );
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
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.xl),
              // Icon Container
              Container(
                width: 80,
                height: 80,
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
                    Icons.sms_outlined,
                    color: AppColors.darkPrimary,
                    size: 38,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              const Text(
                'Phone Verification',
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
                    height: 1.4,
                  ),
                  children: [
                    const TextSpan(text: 'Enter the 6-digit code sent to\n'),
                    TextSpan(
                      text: widget.phoneNumber,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 6 individual OTP cells with paste and auto-advance
              OtpCellInput(
                length: 6,
                onChanged: (code) {
                  _enteredCode = code;
                },
                onCompleted: (code) {
                  _enteredCode = code;
                  _handleVerify(code);
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // Verify Button
              CustomButton(
                title: _isLoading ? 'Verifying...' : 'Verify & Continue',
                isLoading: _isLoading,
                onPressed: () => _handleVerify(),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Resend Countdown
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _countdown > 0
                        ? 'Resend code in ${_countdown}s'
                        : "Didn't receive the code? ",
                    style: const TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: AppTypography.sizeS,
                    ),
                  ),
                  if (_countdown == 0)
                    GestureDetector(
                      onTap: _handleResendCode,
                      child: const Text(
                        'Resend Code',
                        style: TextStyle(
                          color: AppColors.darkPrimary,
                          fontSize: AppTypography.sizeS,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
