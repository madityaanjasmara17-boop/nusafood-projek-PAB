import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../widgets/batik_pattern_painter.dart';

/// Model representing an individual onboarding slide.
class OnboardingSlideData {
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<String> highlights;

  const OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.highlights,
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
      highlights: ['6 Kepulauan', 'Filter Rasa & Bahan', 'Kocok Rasa'],
    ),
    OnboardingSlideData(
      badge: 'WARISAN LELUHUR',
      title: 'Kisah Sejarah & Filosofi Rempah',
      subtitle:
          'Temukan akar budaya, pengaruh jalur rempah antarbangsa masa lampau, serta filosofi sakral di balik setiap hidangan leluhur.',
      icon: Icons.auto_stories_rounded,
      accentColor: AppColors.kunyitGold,
      highlights: ['Fakta Unik', 'Checklist Bahan', 'Mode Masak Fokus'],
    ),
    OnboardingSlideData(
      badge: 'OFFLINE FIRST',
      title: 'Simpan Resep & Favorit 100% Offline',
      subtitle:
          'Akses seluruh database resep, racikan bumbu, dan koleksi kuliner favorit kapan saja tanpa kuota internet atau akun cloud pihak ketiga.',
      icon: Icons.bookmark_added_rounded,
      accentColor: AppColors.forestEmerald,
      highlights: ['Tanpa Internet', 'Paspor Rasa', 'Mode Gelap & Terang'],
    ),
  ];

  Future<void> _completeOnboarding() async {
    HapticFeedback.lightImpact();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, true);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _onNextPressed() {
    HapticFeedback.selectionClick();
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeInOutCubic,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final primaryText =
        isDark ? AppColors.warmSand : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textSecondary : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.borderLight;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: BatikKawungPainter(
                color: (isDark
                        ? AppColors.kunyitGold
                        : AppColors.primaryTerracotta)
                    .withValues(alpha: isDark ? 0.04 : 0.05),
                spacing: 48,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ResponsiveUtils.maxOnboardingWidth,
                ),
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(
                                AppDimens.radiusPill,
                              ),
                              border: Border.all(color: borderColor),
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
                                    color: primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            key: const Key('onboarding_skip_button'),
                            onPressed: _completeOnboarding,
                            style: TextButton.styleFrom(
                              foregroundColor: secondaryText,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingSm,
                                vertical: 4,
                              ),
                            ),
                            child: Text(
                              'Lewati',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.kunyitGold
                                    : AppColors.kunyitGoldDark,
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
                          final accent = (!isDark &&
                                  slide.accentColor == AppColors.kunyitGold)
                              ? AppColors.kunyitGoldDark
                              : slide.accentColor;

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
                                  // Layered Concentric Visual Illustration
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.20),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Container(
                                      width: 136,
                                      height: 136,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: cardBg,
                                        border: Border.all(
                                          color: accent.withValues(alpha: 0.45),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                accent.withValues(alpha: 0.22),
                                            blurRadius: 34,
                                            offset: const Offset(0, 12),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Icon(
                                          slide.icon,
                                          size: 62,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 26),

                                  // Badge Tag
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.13),
                                      borderRadius: BorderRadius.circular(
                                        AppDimens.radiusPill,
                                      ),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Text(
                                      slide.badge,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.5,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppDimens.paddingMd),

                                  // Heading Title
                                  Text(
                                    slide.title,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                      height: 1.25,
                                      color: primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: AppDimens.paddingSm + 2),

                                  // Narrative Subtitle
                                  Text(
                                    slide.subtitle,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      height: 1.55,
                                      color: secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Micro Highlight Pills
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: slide.highlights.map((item) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cardBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border:
                                              Border.all(color: borderColor),
                                        ),
                                        child: Text(
                                          item,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: secondaryText,
                                          ),
                                        ),
                                      );
                                    }).toList(),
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _slides.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: _currentIndex == index ? 28 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentIndex == index
                                      ? AppColors.primaryTerracotta
                                      : (isDark
                                          ? Colors.white.withValues(alpha: 0.2)
                                          : AppColors.deepNavySlate
                                              .withValues(alpha: 0.18)),
                                  borderRadius: BorderRadius.circular(
                                    AppDimens.radiusPill,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimens.paddingLg),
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
        ],
      ),
    );
  }
}
