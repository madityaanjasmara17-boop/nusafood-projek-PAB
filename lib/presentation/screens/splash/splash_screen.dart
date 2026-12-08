import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../logic/auth_provider.dart';
import '../../widgets/batik_pattern_painter.dart';

/// Authoritative Splash Screen providing animated heritage branding and
/// asynchronous session resolution to determine app entrypoint routing.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _pulseAnimation;
  late final Animation<double> _fadeAnimation;

  static const int _minDisplayDurationMs = 2000;
  static const String _keyOnboardingCompleted = 'onboarding_completed';

  @override
  void initState() {
    super.initState();
    _initAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _resolveDestination();
      }
    });
  }

  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  Future<void> _resolveDestination() async {
    final stopwatch = Stopwatch()..start();
    final authProvider = context.read<AuthProvider>();

    final results = await Future.wait([
      authProvider.checkSession(),
      SharedPreferences.getInstance(),
    ]);

    final prefs = results[1] as SharedPreferences;
    final bool onboardingCompleted =
        prefs.getBool(_keyOnboardingCompleted) ?? false;

    final elapsed = stopwatch.elapsedMilliseconds;
    if (elapsed < _minDisplayDurationMs) {
      await Future.delayed(
        Duration(milliseconds: _minDisplayDurationMs - elapsed),
      );
    }

    if (!mounted) return;

    if (authProvider.isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/main');
    } else if (!onboardingCompleted) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      body: Stack(
        children: [
          // Subtle Batik Kawung heritage background pattern
          Positioned.fill(
            child: CustomPaint(
              painter: BatikKawungPainter(
                color: AppColors.kunyitGold.withValues(alpha: 0.045),
                spacing: 48,
              ),
            ),
          ),

          // Ambient radial glow
          Center(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryTerracotta.withValues(alpha: 0.22),
                    AppColors.kunyitGold.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main branding column
          Center(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _pulseAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Concentric heritage emblem
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.kunyitGold.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryTerracotta,
                            AppColors.deepNavySlate,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTerracotta
                                .withValues(alpha: 0.45),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(
                          color: AppColors.kunyitGold.withValues(alpha: 0.7),
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.restaurant_menu_rounded,
                          color: AppColors.warmSand,
                          size: 52,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),
                  Text(
                    'NUSA FOOD',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3.8,
                      color: AppColors.warmSand,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.kunyitGold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.kunyitGold.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Text(
                      'JELAJAH RASA NUSANTARA',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.2,
                        color: AppColors.kunyitGold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom offline badge
          Positioned(
            left: 0,
            right: 0,
            bottom: AppDimens.paddingXl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 96,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 2.5,
                      backgroundColor: Colors.white.withValues(alpha: 0.10),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primaryTerracotta,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 14,
                      color: AppColors.textSecondary.withValues(alpha: 0.65),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '100% Kuliner Otentik Offline',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary.withValues(alpha: 0.75),
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
