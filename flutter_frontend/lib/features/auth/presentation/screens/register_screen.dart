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
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _termsAccepted = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the Terms of Service')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final otpSent = await ref.read(authProvider.notifier).sendOtp(email);
    setState(() => _isLoading = false);

    if (otpSent && mounted) {
      context.push('/otp', extra: {
        'name': name,
        'email': email,
        'password': password,
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send verification code. Please try again.')),
      );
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

              // Email Address
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
                child: Text(
                  'EMAIL ADDRESS',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                    fontWeight: AppTypography.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              CustomInput(
                placeholder: 'name@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                leftIcon: const Icon(
                  AppIcons.mail,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Password
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
                child: Text(
                  'PASSWORD',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                    fontWeight: AppTypography.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              CustomInput(
                placeholder: '........',
                controller: _passwordController,
                obscureText: !_showPassword,
                leftIcon: const Icon(
                  AppIcons.lock,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
                rightIcon: Icon(
                  _showPassword ? AppIcons.eyeOff : AppIcons.eye,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
                onRightIconTap: () {
                  setState(() => _showPassword = !_showPassword);
                },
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
                title: _isLoading ? 'Creating Account...' : 'Create Account',
                isLoading: _isLoading,
                onPressed: _handleRegister,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Divider
              const Center(
                child: Text(
                  'OR CONTINUE WITH',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                    fontWeight: AppTypography.medium,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Social Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialCircleButton(
                    child: const Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFFEA4335),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  _socialCircleButton(
                    child: const Text(
                      '🍎',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  _socialCircleButton(
                    child: const Icon(
                      AppIcons.moreHorizontal,
                      color: AppColors.darkTextSecondary,
                      size: 20,
                    ),
                  ),
                ],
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

  Widget _socialCircleButton({required Widget child}) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Center(child: child),
    );
  }
}
