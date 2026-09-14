import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class CustomButton extends StatefulWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isSecondary;
  final bool isDestructive;
  final bool isLoading;
  final Widget? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isPrimary = true,
    this.isSecondary = false,
    this.isDestructive = false,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 52.0,
    this.borderRadius = AppSpacing.radiusM,
    this.padding,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    Border? border;

    if (widget.isDestructive) {
      backgroundColor = AppColors.danger.withValues(alpha: 0.15);
      textColor = AppColors.danger;
      border = Border.all(color: AppColors.danger.withValues(alpha: 0.3), width: 1);
    } else if (widget.isSecondary) {
      backgroundColor = AppColors.darkSurface;
      textColor = AppColors.darkText;
      border = Border.all(color: AppColors.darkBorder, width: 1);
    } else if (widget.isPrimary) {
      backgroundColor = widget.onPressed == null || widget.isLoading
          ? AppColors.darkPrimary.withValues(alpha: 0.6)
          : AppColors.darkPrimary;
      textColor = Colors.white;
    } else {
      backgroundColor = Colors.transparent;
      textColor = AppColors.darkPrimary;
    }

    return GestureDetector(
      onTapDown: (_) {
        if (widget.onPressed != null && !widget.isLoading) {
          setState(() => _isPressed = true);
        }
      },
      onTapUp: (_) {
        if (_isPressed) setState(() => _isPressed = false);
      },
      onTapCancel: () {
        if (_isPressed) setState(() => _isPressed = false);
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: border,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              onTap: widget.isLoading ? null : widget.onPressed,
              child: Center(
                child: widget.isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[
                            widget.icon!,
                            const SizedBox(width: AppSpacing.s),
                          ],
                          Text(
                            widget.title,
                            style: TextStyle(
                              color: textColor,
                              fontSize: AppTypography.sizeM,
                              fontWeight: AppTypography.semiBold,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
