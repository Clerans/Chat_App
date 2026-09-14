import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class CustomInput extends StatefulWidget {
  final String? label;
  final String? placeholder;
  final String? errorText;
  final TextEditingController? controller;
  final String? value;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final Widget? leftIcon;
  final Widget? rightIcon;
  final VoidCallback? onRightIconTap;
  final TextInputType keyboardType;
  final TextAlign textAlign;
  final bool enabled;

  const CustomInput({
    super.key,
    this.label,
    this.placeholder,
    this.errorText,
    this.controller,
    this.value,
    this.onChanged,
    this.obscureText = false,
    this.leftIcon,
    this.rightIcon,
    this.onRightIconTap,
    this.keyboardType = TextInputType.text,
    this.textAlign = TextAlign.start,
    this.enabled = true,
  });

  @override
  State<CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<CustomInput> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  late TextEditingController _effectiveController;

  @override
  void initState() {
    super.initState();
    _effectiveController = widget.controller ?? TextEditingController(text: widget.value);
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void didUpdateWidget(covariant CustomInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == null && widget.value != null && widget.value != _effectiveController.text) {
      _effectiveController.text = widget.value!;
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _effectiveController.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.s),
            child: Text(
              widget.label!,
              style: const TextStyle(
                color: AppColors.darkTextSecondary,
                fontSize: AppTypography.sizeS,
                fontWeight: AppTypography.medium,
              ),
            ),
          ),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.darkInputBackground,
            borderRadius: BorderRadius.circular(AppSpacing.radiusM),
            border: Border.all(
              color: widget.errorText != null && widget.errorText!.isNotEmpty
                  ? AppColors.danger
                  : (_isFocused ? AppColors.darkPrimary : AppColors.darkBorder),
              width: _isFocused || (widget.errorText != null && widget.errorText!.isNotEmpty) ? 1.5 : 1.0,
            ),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: (widget.errorText != null && widget.errorText!.isNotEmpty
                              ? AppColors.danger
                              : AppColors.darkPrimary)
                          .withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 0),
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: Row(
            children: [
              if (widget.leftIcon != null) ...[
                widget.leftIcon!,
                const SizedBox(width: AppSpacing.m),
              ],
              Expanded(
                child: TextField(
                  controller: _effectiveController,
                  focusNode: _focusNode,
                  onChanged: widget.onChanged,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textAlign: widget.textAlign,
                  enabled: widget.enabled,
                  style: const TextStyle(
                    color: AppColors.darkText,
                    fontSize: AppTypography.sizeM,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.placeholder,
                    hintStyle: const TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: AppTypography.sizeM,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (widget.rightIcon != null) ...[
                GestureDetector(
                  onTap: widget.onRightIconTap,
                  child: widget.rightIcon!,
                ),
              ],
            ],
          ),
        ),
        if (widget.errorText != null && widget.errorText!.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs, top: AppSpacing.xs),
            child: Text(
              widget.errorText!,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: AppTypography.sizeXs,
                fontWeight: AppTypography.medium,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
