import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/utils/responsive_utils.dart';

/// Model representing an individual onboarding slide.
class OnboardingSlideData {
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });
}

/// 3-Slide visual onboarding walkthrough introducing Nusa Food's core capabilities.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const String _keyOnboardingCompleted = 'onboarding_completed';

  static const List<OnboardingSlideData> _slides = [
    OnboardingSlideData(
      badge: 'EKSPEDISI RASA',
      title: '35+ Kuliner Tradisional Nusantara',
      subtitle:
          'Jelajahi sajian legendaris dari Sabang hingga Merauke, lengkap dengan narasi sejarah mendalam dan panduan resep bumbu otentik.',
      icon: Icons.restaurant_menu_rounded,
      accentColor: AppColors.primaryTerracotta,
    ),
    OnboardingSlideData(
      badge: 'WARISAN LELUHUR',
      title: 'Kisah Sejarah & Filosofi Rempah',
      subtitle:
          'Temukan akar budaya, pengaruh jalur rempah antarbangsa masa lampau, serta filosofi sakral di balik setiap hidangan leluhur.',
      icon: Icons.auto_stories_rounded,
      accentColor: AppColors.kunyitGold,
    ),
    OnboardingSlideData(
      badge: 'OFFLINE FIRST',
      title: 'Simpan Resep & Favorit 100% Offline',
      subtitle:
          'Akses seluruh database resep, racikan bumbu, dan koleksi kuliner favorit kapan saja tanpa kuota internet atau akun cloud pihak ketiga.',
      icon: Icons.bookmark_added_rounded,
      accentColor: AppColors.forestEmerald,
    ),
  ];

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _onNextPressed() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkCharcoalOled,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxOnboardingWidth),
            child: Column(
          children: [
            // Top Navigation Bar (Branding & Skip Button)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingLg,
                vertical: AppDimens.paddingSm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // App branding badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardObsidian,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_dining_rounded,
                          size: 14,
                          color: AppColors.primaryTerracotta,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'NUSA FOOD',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: AppColors.warmSand,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // "Lewati" (Skip) Action
                  TextButton(
                    key: const Key('onboarding_skip_button'),
                    onPressed: _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingSm,
                        vertical: 4,
                      ),
                    ),
                    child: Text(
                      'Lewati',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kunyitGold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Middle PageView Carousel
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingXl,
                        vertical: AppDimens.paddingSm,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Central Visual Illustration Container
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.cardObsidian,
                              border: Border.all(
                                color: slide.accentColor.withValues(alpha: 0.35),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: slide.accentColor.withValues(alpha: 0.2),
                                  blurRadius: 36,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                slide.icon,
                                size: 64,
                                color: slide.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Badge Tag
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: slide.accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                AppDimens.radiusPill,
                              ),
                              border: Border.all(
                                color: slide.accentColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              slide.badge,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                                color: slide.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimens.paddingSm + 4),
                          // Heading Title
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                              color: AppColors.warmSand,
                            ),
                          ),
                          const SizedBox(height: AppDimens.paddingSm + 2),
                          // Narrative Subtitle
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              height: 1.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Bottom Controls (Pill Indicators & CTA Button)
            Padding(
              padding: const EdgeInsets.all(AppDimens.paddingLg),
              child: Column(
                children: [
                  // Pill-shaped Dynamic Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentIndex == index ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? AppColors.primaryTerracotta
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusPill,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),
                  // CTA Action Button (Lanjut / Mulai Jelajah)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      key: const Key('onboarding_next_button'),
                      onPressed: _onNextPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTerracotta,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusMd,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentIndex == _slides.length - 1
                                ? 'Mulai Jelajah'
                                : 'Lanjut',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentIndex == _slides.length - 1
                                ? Icons.explore_rounded
                                : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }
}
