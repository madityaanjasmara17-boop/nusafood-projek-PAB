import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/constants/app_typography.dart';

enum CustomButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  danger,
}

enum CustomButtonSize {
  small,
  medium,
  large,
}

/// A luxury interactive button for Nusa Food adhering to PRD specifications:
/// - 0.96x tap scale micro-interaction with haptic feedback
/// - Primary, Secondary, Outline, Ghost, and Danger variants
/// - Small, Medium, and Large sizing options
/// - Loading state with spinner
/// - Leading/trailing icon support
class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final CustomButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? icon;
  final IconData? iconData;
  final bool isIconLeading;
  final BorderRadius? borderRadius;
  final Color? textColor;
  final Color? borderColor;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.size = CustomButtonSize.large,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.iconData,
    this.isIconLeading = true,
    this.borderRadius,
    this.textColor,
    this.borderColor,
    this.backgroundColor,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  void _handleTapDown(TapDownDetails details) {
    if (!_isEnabled) return;
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
  }

  Widget? _buildIconWidget(Color color, double iconSize) {
    if (widget.icon != null) {
      return widget.icon;
    }
    if (widget.iconData != null) {
      return Icon(widget.iconData, color: color, size: iconSize);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final height = _getHeight(widget.size);
    final textStyle = _getTextStyle(widget.size);
    final foregroundColor = widget.textColor ?? _getForegroundColor(widget.variant);
    final bgColor = widget.backgroundColor ?? _getBackgroundColor(widget.variant);
    final border = _getBorder(widget.variant);
    final boxShadow = _getBoxShadow(widget.variant);
    final effectiveRadius = widget.borderRadius ?? AppDimens.borderRadiusMd;
    final iconWidget = _buildIconWidget(foregroundColor, height * 0.42);

    Widget content = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: height * 0.38,
            height: height * 0.38,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: AppDimens.paddingSm),
        ] else if (iconWidget != null && widget.isIconLeading) ...[
          iconWidget,
          const SizedBox(width: AppDimens.paddingSm),
        ],
        Flexible(
          child: Text(
            widget.text,
            style: textStyle.copyWith(color: foregroundColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!widget.isLoading && iconWidget != null && !widget.isIconLeading) ...[
          const SizedBox(width: AppDimens.paddingSm),
          iconWidget,
        ],
      ],
    );

    Widget buttonBody = AnimatedContainer(
      duration: AppDimens.shortAnimationDuration,
      height: height,
      padding: _getPadding(widget.size),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: effectiveRadius,
        border: border,
        boxShadow: (_isEnabled && !_isPressed) ? boxShadow : null,
      ),
      alignment: Alignment.center,
      child: content,
    );

    return AnimatedScale(
      scale: (_isPressed && _isEnabled) ? AppDimens.buttonPressedScale : 1.0,
      duration: AppDimens.buttonScaleDuration,
      curve: AppDimens.buttonScaleCurve,
      child: Opacity(
        opacity: _isEnabled ? 1.0 : 0.5,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: widget.isFullWidth
              ? SizedBox(width: double.infinity, child: buttonBody)
              : buttonBody,
        ),
      ),
    );
  }

  double _getHeight(CustomButtonSize size) {
    switch (size) {
      case CustomButtonSize.small:
        return AppDimens.buttonHeightSm;
      case CustomButtonSize.medium:
        return AppDimens.buttonHeightMd;
      case CustomButtonSize.large:
        return AppDimens.buttonHeightLg;
    }
  }

  EdgeInsets _getPadding(CustomButtonSize size) {
    switch (size) {
      case CustomButtonSize.small:
        return AppDimens.buttonPaddingSm;
      case CustomButtonSize.medium:
        return AppDimens.buttonPaddingMd;
      case CustomButtonSize.large:
        return AppDimens.buttonPaddingLg;
    }
  }

  TextStyle _getTextStyle(CustomButtonSize size) {
    switch (size) {
      case CustomButtonSize.small:
        return AppTypography.labelMedium();
      case CustomButtonSize.medium:
        return AppTypography.labelLarge();
      case CustomButtonSize.large:
        return AppTypography.labelLarge().copyWith(fontSize: 16.0);
    }
  }

  Color _getForegroundColor(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.primary:
        return Colors.white;
      case CustomButtonVariant.secondary:
        return Colors.white;
      case CustomButtonVariant.outline:
        return AppColors.primaryTerracotta;
      case CustomButtonVariant.ghost:
        return AppColors.primaryTerracotta;
      case CustomButtonVariant.danger:
        return Colors.white;
    }
  }

  Color _getBackgroundColor(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.primary:
        return AppColors.primaryTerracotta;
      case CustomButtonVariant.secondary:
        return AppColors.deepNavySlate;
      case CustomButtonVariant.outline:
        return Colors.transparent;
      case CustomButtonVariant.ghost:
        return Colors.transparent;
      case CustomButtonVariant.danger:
        return AppColors.error;
    }
  }

  Border? _getBorder(CustomButtonVariant variant) {
    if (widget.borderColor != null) {
      return Border.all(color: widget.borderColor!, width: 1.5);
    }
    switch (variant) {
      case CustomButtonVariant.outline:
        return Border.all(color: AppColors.primaryTerracotta, width: 1.5);
      default:
        return null;
    }
  }

  List<BoxShadow>? _getBoxShadow(CustomButtonVariant variant) {
    switch (variant) {
      case CustomButtonVariant.primary:
        return AppDimens.buttonPrimaryShadow;
      default:
        return null;
    }
  }
}
