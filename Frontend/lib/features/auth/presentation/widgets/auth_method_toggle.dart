import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

enum AuthMethod { email, phone }

class AuthMethodToggle extends StatelessWidget {
  final AuthMethod selectedMethod;
  final ValueChanged<AuthMethod> onMethodChanged;

  const AuthMethodToggle({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusM),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildOption(
              context: context,
              title: 'Email',
              icon: Icons.email_outlined,
              isSelected: selectedMethod == AuthMethod.email,
              onTap: () => onMethodChanged(AuthMethod.email),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildOption(
              context: context,
              title: 'Phone',
              icon: Icons.phone_android_outlined,
              isSelected: selectedMethod == AuthMethod.phone,
              onTap: () => onMethodChanged(AuthMethod.phone),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusM - 2),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.darkPrimary.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.darkTextSecondary,
            ),
            const SizedBox(width: AppSpacing.s),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.darkTextSecondary,
                fontSize: AppTypography.sizeM,
                fontWeight: isSelected ? AppTypography.bold : AppTypography.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
