import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_icons.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_input.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_method_toggle.dart';
import '../widgets/country_code_picker.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  AuthMethod _selectedMethod = AuthMethod.email;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Country _selectedCountry = kSupportedCountries[0]; // Default: US (+1)
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.darkDanger,
      ),
    );
  }

  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !_isValidEmail(email)) {
      _showError('Please enter a valid email address');
      return;
    }

    if (password.isEmpty) {
      _showError('Please enter your password');
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref.read(authProvider.notifier).loginWithEmail(
          email: email,
          password: password,
        );

    setState(() => _isLoading = false);

    if (success && mounted) {
      // Check if user is verified or needs verification screen
      final isVerified = await ref.read(authProvider.notifier).checkEmailVerified();
      if (!isVerified && mounted) {
        // Send them to verification screen if unverified
        context.push('/email-verify', extra: {'email': email});
      } else if (mounted) {
        context.go('/home');
      }
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Invalid email or password.';
      _showError(error);
    }
  }

  Future<void> _handlePhoneSendOtp() async {
    final rawPhone = _phoneController.text.trim();

    if (rawPhone.isEmpty || rawPhone.replaceAll(RegExp(r'\D'), '').length < 6) {
      _showError('Please enter a valid phone number');
      return;
    }

    final fullPhone = '${_selectedCountry.dialCode}${rawPhone.replaceAll(RegExp(r'^[0\s]+'), '')}';

    setState(() => _isLoading = true);

    final success = await ref.read(authProvider.notifier).sendPhoneOtp(fullPhone);

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.push('/otp', extra: {
        'phoneNumber': fullPhone,
        'isRegister': false,
      });
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Failed to send verification code.';
      _showError(error);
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
        _showError(error);
      }
    }
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: _emailController.text.trim());
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.darkSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Reset Password',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontWeight: AppTypography.bold,
                  fontSize: AppTypography.sizeL,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter your registered email address to receive password reset instructions.',
                    style: TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: AppTypography.sizeS,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  CustomInput(
                    placeholder: 'you@example.com',
                    controller: resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    leftIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.darkTextSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSending ? null : () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.darkTextSecondary),
                  ),
                ),
                TextButton(
                  onPressed: isSending
                      ? null
                      : () async {
                          final email = resetEmailController.text.trim();
                          if (email.isEmpty || !_isValidEmail(email)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a valid email address'),
                                backgroundColor: AppColors.darkDanger,
                              ),
                            );
                            return;
                          }

                          final messenger = ScaffoldMessenger.of(context);
                          final navigator = Navigator.of(ctx);

                          setDialogState(() => isSending = true);
                          final sent = await ref.read(authProvider.notifier).sendPasswordResetEmail(email);
                          setDialogState(() => isSending = false);

                          if (sent) {
                            navigator.pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Password reset link sent to $email'),
                              ),
                            );
                          } else {
                            final err = ref.read(authProvider).errorMessage ?? 'Failed to send reset email';
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(err),
                                backgroundColor: AppColors.darkDanger,
                              ),
                            );
                          }
                        },
                  child: Text(
                    isSending ? 'Sending...' : 'Send Reset Link',
                    style: const TextStyle(
                      color: AppColors.darkPrimary,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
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
                // Header Logo with Glow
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
                  'Sign in to your Chat App account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeM,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Method Selector: [ Email ] [ Phone ]
                AuthMethodToggle(
                  selectedMethod: _selectedMethod,
                  onMethodChanged: (method) {
                    setState(() => _selectedMethod = method);
                  },
                ),
                const SizedBox(height: AppSpacing.xl),

                // Form Inputs based on Selected Method
                if (_selectedMethod == AuthMethod.email) ...[
                  // Email Address
                  CustomInput(
                    label: 'Email Address',
                    placeholder: 'you@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    leftIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.darkTextSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),

                  // Password
                  CustomInput(
                    label: 'Password',
                    placeholder: 'Enter your password',
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    leftIcon: const Icon(
                      Icons.lock_outline,
                      color: AppColors.darkTextSecondary,
                      size: 20,
                    ),
                    rightIcon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.darkTextSecondary,
                      size: 20,
                    ),
                    onRightIconTap: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  const SizedBox(height: AppSpacing.s),

                  // Forgot Password Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: _showForgotPasswordDialog,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: AppColors.darkPrimary,
                            fontSize: AppTypography.sizeS,
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // Phone Number Input with Country Picker
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
                      child: Text(
                        'Phone Number',
                        style: TextStyle(
                          color: AppColors.darkTextSecondary,
                          fontSize: AppTypography.sizeS,
                          fontWeight: AppTypography.medium,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountryCodePickerButton(
                        selectedCountry: _selectedCountry,
                        onCountrySelected: (country) {
                          setState(() => _selectedCountry = country);
                        },
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: CustomInput(
                          placeholder: '555 123 4567',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          leftIcon: const Icon(
                            AppIcons.phone,
                            color: AppColors.darkTextSecondary,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: AppSpacing.xs),
                      child: Text(
                        'We will send a 6-digit SMS verification code.',
                        style: TextStyle(
                          color: AppColors.darkTextSecondary,
                          fontSize: AppTypography.sizeXs,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),

                // Submit Button
                CustomButton(
                  title: _isLoading
                      ? (_selectedMethod == AuthMethod.email ? 'Signing In...' : 'Sending Code...')
                      : (_selectedMethod == AuthMethod.email ? 'Log In' : 'Send Verification Code'),
                  isLoading: _isLoading,
                  onPressed: _selectedMethod == AuthMethod.email ? _handleEmailLogin : _handlePhoneSendOtp,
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
                          'Continue with Google (Gmail)',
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
