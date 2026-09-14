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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  AuthMethod _selectedMethod = AuthMethod.email;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Country _selectedCountry = kSupportedCountries[0]; // Default: US (+1)
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _termsAccepted = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  Future<void> _handleEmailRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.length < 2) {
      _showError('Please enter your full name (minimum 2 characters)');
      return;
    }

    if (email.isEmpty || !_isValidEmail(email)) {
      _showError('Please enter a valid email address');
      return;
    }

    if (password.length < 6) {
      _showError('Password must be at least 6 characters long');
      return;
    }

    if (password != confirmPassword) {
      _showError('Passwords do not match. Please verify.');
      return;
    }

    if (!_termsAccepted) {
      _showError('Please accept the Terms of Service & Privacy Policy');
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref.read(authProvider.notifier).registerWithEmail(
          name: name,
          email: email,
          password: password,
        );

    setState(() => _isLoading = false);

    if (success && mounted) {
      context.push('/email-verify', extra: {'email': email});
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Registration failed. Please try again.';
      _showError(error);
    }
  }

  Future<void> _handlePhoneRegister() async {
    final name = _nameController.text.trim();
    final rawPhone = _phoneController.text.trim();

    if (name.length < 2) {
      _showError('Please enter your full name (minimum 2 characters)');
      return;
    }

    if (rawPhone.isEmpty || rawPhone.replaceAll(RegExp(r'\D'), '').length < 6) {
      _showError('Please enter a valid phone number');
      return;
    }

    if (!_termsAccepted) {
      _showError('Please accept the Terms of Service & Privacy Policy');
      return;
    }

    final fullPhone = '${_selectedCountry.dialCode}${rawPhone.replaceAll(RegExp(r'^[0\s]+'), '')}';

    setState(() => _isLoading = true);

    final otpSent = await ref.read(authProvider.notifier).sendPhoneOtp(fullPhone);

    setState(() => _isLoading = false);

    if (otpSent && mounted) {
      context.push('/otp', extra: {
        'name': name,
        'phoneNumber': fullPhone,
        'isRegister': true,
      });
    } else if (mounted) {
      final error = ref.read(authProvider).errorMessage ?? 'Failed to send SMS verification code.';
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
              // Header with Back Button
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
              const SizedBox(height: AppSpacing.s),
              const Center(
                child: Text(
                  'Join Chat App to connect and message securely',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeS,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),

              // Full Name Field (Common to both methods)
              CustomInput(
                label: 'FULL NAME',
                placeholder: 'e.g. Sarah Jenkins',
                controller: _nameController,
                leftIcon: const Icon(
                  AppIcons.user,
                  color: AppColors.darkTextSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(height: AppSpacing.m),

              // Auth Method Selector (Email / Phone)
              const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
                child: Text(
                  'REGISTER WITH',
                  style: TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: AppTypography.sizeXs,
                    fontWeight: AppTypography.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              AuthMethodToggle(
                selectedMethod: _selectedMethod,
                onMethodChanged: (method) {
                  setState(() => _selectedMethod = method);
                },
              ),
              const SizedBox(height: AppSpacing.l),

              // Conditionally Render Email or Phone Fields
              if (_selectedMethod == AuthMethod.email) ...[
                // Email Address
                CustomInput(
                  label: 'EMAIL ADDRESS',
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
                  label: 'PASSWORD',
                  placeholder: 'At least 6 characters',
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
                const SizedBox(height: AppSpacing.m),

                // Confirm Password
                CustomInput(
                  label: 'CONFIRM PASSWORD',
                  placeholder: 'Re-enter your password',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  leftIcon: const Icon(
                    Icons.lock_reset_outlined,
                    color: AppColors.darkTextSecondary,
                    size: 20,
                  ),
                  rightIcon: Icon(
                    _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.darkTextSecondary,
                    size: 20,
                  ),
                  onRightIconTap: () {
                    setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                  },
                ),
              ] else ...[
                // Phone Number with Country Picker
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
              ],
              const SizedBox(height: AppSpacing.l),

              // Terms & Privacy Checkbox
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
                            style: TextStyle(
                              color: AppColors.darkPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(
                              color: AppColors.darkPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Action Button
              CustomButton(
                title: _isLoading
                    ? (_selectedMethod == AuthMethod.email ? 'Creating Account...' : 'Sending SMS Code...')
                    : (_selectedMethod == AuthMethod.email ? 'Create Account' : 'Continue with Phone'),
                isLoading: _isLoading,
                onPressed: _selectedMethod == AuthMethod.email ? _handleEmailRegister : _handlePhoneRegister,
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
