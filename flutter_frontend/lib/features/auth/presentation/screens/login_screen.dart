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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in email and password')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authProvider.notifier).login(email, password);
    setState(() => _isLoading = false);

    if (success && mounted) {
      context.go('/home');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed. Please check your credentials.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: AppSpacing.m),
                // Header Logo
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.darkPrimary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkPrimary.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      AppIcons.messageSquareFilled,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                const Text(
                  'Welcome Back',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 28,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                const Text(
                  'Please enter your details to sign in',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeM,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Form
                CustomInput(
                  label: 'Email Address',
                  placeholder: 'name@company.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  leftIcon: const Icon(
                    AppIcons.mail,
                    color: AppColors.darkTextSecondary,
                    size: 20,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: AppSpacing.xs),
                      child: Text(
                        'Password',
                        style: TextStyle(
                          color: AppColors.darkTextSecondary,
                          fontSize: AppTypography.sizeS,
                          fontWeight: AppTypography.medium,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Password reset link sent')),
                        );
                      },
                      child: const Text(
                        'Forgot?',
                        style: TextStyle(
                          color: AppColors.darkPrimary,
                          fontSize: AppTypography.sizeS,
                          fontWeight: AppTypography.medium,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),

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
                const SizedBox(height: AppSpacing.xl),

                // Sign In Button
                CustomButton(
                  title: _isLoading ? 'Signing In...' : 'Sign In',
                  isLoading: _isLoading,
                  onPressed: _handleLogin,
                ),
                const SizedBox(height: AppSpacing.xl),

                // Divider
                Row(
                  children: const [
                    Expanded(child: Divider(color: AppColors.darkBorder)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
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
                    Expanded(child: Divider(color: AppColors.darkBorder)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Social Buttons
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                          border: Border.all(color: AppColors.darkBorder),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                            onTap: () {},
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Text(
                                  'G',
                                  style: TextStyle(
                                    color: Color(0xFFEA4335),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Google',
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontWeight: AppTypography.medium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                          border: Border.all(color: AppColors.darkBorder),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                            onTap: () {},
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Text(
                                  '🍎',
                                  style: TextStyle(fontSize: 18),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Apple',
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontWeight: AppTypography.medium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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
                      "Don't have an account? ",
                      style: TextStyle(color: AppColors.darkTextSecondary),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          color: AppColors.darkPrimary,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
