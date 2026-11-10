import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';

/// Interactive heart button with luxury heartbeat pulse micro-animation (1.0 -> 1.35 -> 1.0)
/// and haptic feedback conforming to Nusa Food GDD Section 3.5.
class HeartButton extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onTap;
  final double size;
  final Color activeColor;
  final Color inactiveColor;
  final Color? backgroundColor;
  final bool useGlassmorphism;
  final String? tooltip;

  const HeartButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.size = 24.0,
    this.activeColor = AppColors.heartActive,
    this.inactiveColor = AppColors.heartInactive,
    this.backgroundColor,
    this.useGlassmorphism = false,
    this.tooltip,
  });

  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    // Heartbeat pulse: 1.0 -> 1.35 -> 1.0
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.35)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.35, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 55,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(HeartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFavorite != oldWidget.isFavorite && widget.isFavorite) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.mediumImpact();
    if (!widget.isFavorite) {
      _controller.forward(from: 0.0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBg = widget.backgroundColor ??
        (widget.useGlassmorphism
            ? Colors.black.withValues(alpha: 0.35)
            : AppColors.cardObsidian.withValues(alpha: 0.85));

    Widget buttonContent = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleTap,
        customBorder: const CircleBorder(),
        splashColor: widget.activeColor.withValues(alpha: 0.2),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                widget.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey<bool>(widget.isFavorite),
                size: widget.size,
                color: widget.isFavorite
                    ? widget.activeColor
                    : widget.inactiveColor,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.useGlassmorphism) {
      return ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              color: effectiveBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
            child: buttonContent,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: buttonContent,
    );
  }
}
