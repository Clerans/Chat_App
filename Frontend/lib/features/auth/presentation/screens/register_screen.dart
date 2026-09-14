import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/shared/widgets/custom_button.dart';
import 'package:flutter_frontend/shared/widgets/custom_input.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _termsAccepted = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your full name and phone number'),
          backgroundColor: AppColors.darkDanger,
        ),
      );
      return;
    }

    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms of Service'),
          backgroundColor: AppColors.darkDanger,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final otpSent = await ref.read(authProvider.notifier).sendPhoneOtp(phone);

    setState(() => _isLoading = false);

    if (otpSent && mounted) {
      context.push('/otp', extra: {
        'name': name,
        'phoneNumber': phone,
        'isRegister': true,
      });
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Failed to send SMS verification code.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.darkDanger,
        ),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    final success = await ref.read(authProvider.notifier).signInWithGoogle();
    setState(() => _isLoading = false);

    if (success && mounted) {
      context.go('/home');
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.darkDanger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.darkSurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          AppIcons.arrowLeft,
                          color: AppColors.darkText,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    'Create Account',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: AppTypography.sizeL,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Full Name
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
                child: Text(
                  'FULL NAME',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                    fontWeight: AppTypography.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              CustomInput(
                placeholder: 'John Doe',
                controller: _nameController,
                leftIcon: const Icon(
                  AppIcons.user,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Phone Number
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
                child: Text(
                  'PHONE NUMBER',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                    fontWeight: AppTypography.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              CustomInput(
                placeholder: '+1 555 123 4567',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                leftIcon: const Icon(
                  AppIcons.phone,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs),
                child: Text(
                  'We will send a 6-digit SMS verification code to this number.',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Terms and Privacy Checkbox
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() => _termsAccepted = !_termsAccepted);
                    },
                    child: Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(top: 2, right: AppSpacing.m),
                      decoration: BoxDecoration(
                        color: _termsAccepted ? AppColors.darkPrimary : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _termsAccepted ? AppColors.darkPrimary : AppColors.darkTextSecondary,
                          width: 1.5,
                        ),
                      ),
                      child: _termsAccepted
                          ? const Center(
                              child: Icon(Icons.check, size: 16, color: Colors.white),
                            )
                          : null,
                    ),
                  ),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: AppColors.darkTextSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(text: 'By creating an account, you agree to our \n'),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(color: AppColors.darkPrimary),
                          ),
                          TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(color: AppColors.darkPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Create Account Button
              CustomButton(
                title: _isLoading ? 'Sending SMS Code...' : 'Continue with Phone',
                isLoading: _isLoading,
                onPressed: _handleRegister,
              ),
              const SizedBox(height: AppSpacing.l),

              // OR Divider
              Row(
                children: [
                  Expanded(
                    child: Container(height: 1, color: AppColors.darkBorder),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
                    child: Text(
                      'OR',
                      style: TextStyle(
                        color: AppColors.darkTextSecondary,
                        fontSize: AppTypography.sizeXs,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(height: 1, color: AppColors.darkBorder),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),

              // Google Sign In Button
              InkWell(
                onTap: _isLoading ? null : _handleGoogleSignIn,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.network(
                        'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/480px-Google_%22G%22_logo.svg.png',
                        width: 22,
                        height: 22,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.g_mobiledata,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      const Text(
                        'Sign up with Google (Gmail)',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: AppTypography.sizeM,
                          fontWeight: AppTypography.semiBold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(color: AppColors.darkTextSecondary),
                  ),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Text(
                      'Log in',
                      style: TextStyle(
                        color: AppColors.darkPrimary,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
