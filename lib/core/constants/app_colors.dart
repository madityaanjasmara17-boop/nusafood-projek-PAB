import 'package:flutter/material.dart';

/// Design tokens for the "Rempah Nusantara" color palette of Nusa Food.
///
/// Derived from Indonesian heritage spices, traditional architecture, and natural ingredients:
/// - Terracotta (#E07A5F): Candi brick & chili spice, primary brand accent.
/// - Deep Navy Slate (#3D405B): Clove & deep indigo, secondary contrasting tone.
/// - Forest Emerald (#81B29A): Banana leaf & fresh herbs, accent and success badge.
/// - Kunyit Gold (#F2CC8F): Turmeric & star anise, rating and highlight accent.
/// - Warm Sand (#F4F1DE): Traditional dluwang paper, light mode background.
/// - Dark Charcoal OLED (#121318): Battery-saving midnight OLED dark background.
/// - Card Obsidian (#1A1B22): Elevated card and container background.
class AppColors {
  AppColors._();

  // --- Core Rempah Brand Palette ---
  static const Color primaryTerracotta = Color(0xFFE07A5F);
  static const Color primaryTerracottaDark = Color(0xFFC9654B);
  static const Color primaryTerracottaLight = Color(0xFFF4A28C);

  static const Color deepNavySlate = Color(0xFF3D405B);
  static const Color deepNavySlateDark = Color(0xFF2B2D42);
  static const Color deepNavySlateLight = Color(0xFF545775);

  static const Color forestEmerald = Color(0xFF81B29A);
  static const Color forestEmeraldDark = Color(0xFF679B82);
  static const Color forestEmeraldLight = Color(0xFFA5C9B7);

  static const Color kunyitGold = Color(0xFFF2CC8F);
  static const Color kunyitGoldDark = Color(0xFFD97706);
  static const Color kunyitGoldLight = Color(0xFFFDE8C4);

  // --- Canvas & Surfaces ---
  static const Color warmSand = Color(0xFFF4F1DE);
  static const Color warmSandDark = Color(0xFFEAE5C8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceLightSecondary = Color(0xFFFAF8F0);

  static const Color darkCharcoal = Color(0xFF121318);
  static const Color darkCharcoalOled = darkCharcoal;
  static const Color darkOled = darkCharcoal;

  static const Color cardObsidian = Color(0xFF1A1B22);
  static const Color cardDark = cardObsidian;
  static const Color elevatedObsidian = Color(0xFF242631);
  static const Color surfaceDarkHigher = Color(0xFF2E303D);

  // --- Text Colors (Dark Mode) ---
  static const Color textDarkPrimary = Color(0xFFF3EDE2);
  static const Color textPrimaryDark = textDarkPrimary;
  static const Color textPrimaryLight = textDarkPrimary;
  static const Color textDarkSecondary = Color(0xFFA29BAA);
  static const Color textSecondaryDark = textDarkSecondary;
  static const Color textSecondary = textDarkSecondary;
  static const Color textDarkTertiary = Color(0xFF6B6675);

  // --- Text Colors (Light Mode) ---
  static const Color textLightPrimary = Color(0xFF1E1B18);
  static const Color textLightSecondary = Color(0xFF5D5A60);
  static const Color textLightTertiary = Color(0xFF9E9B96);

  // --- Functional & Status Colors ---
  static const Color error = Color(0xFFE63946);
  static const Color errorRed = error;
  static const Color success = Color(0xFF81B29A);
  static const Color warning = Color(0xFFF2CC8F);
  static const Color info = Color(0xFF457B9D);
  static const Color heartActive = Color(0xFFE07A5F);
  static const Color heartInactive = Color(0xFFA29BAA);

  // --- Borders & Dividers ---
  static const Color borderDark = Color(0x1AFFFFFF); // 10% white
  static const Color borderDarkFocused = Color(0x66E07A5F); // 40% Terracotta
  static const Color borderLight = Color(0x1F000000); // 12% black
  static const Color borderLightFocused = Color(0x66E07A5F);

  // --- Gradients ---
  /// Hero banner gradient pairing subtle Terracotta with Deep Slate
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x26E07A5F), // 15% Terracotta
      Color(0x333D405B), // 20% Deep Navy Slate
    ],
  );

  /// Primary action gradient for luxury CTA buttons
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFE07A5F),
      Color(0xFFC9654B),
    ],
  );

  /// Gold rating badge gradient for "Bintang 5" chips
  static const LinearGradient goldBadgeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF59E0B),
      Color(0xFFD97706),
    ],
  );

  /// Card dark gradient with subtle depth
  static const LinearGradient cardDarkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1E202A),
      Color(0xFF15161C),
    ],
  );

  /// Shimmer copper-gold gradient for skeleton loaders
  static const LinearGradient shimmerDarkGradient = LinearGradient(
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
    stops: [0.1, 0.5, 0.9],
    colors: [
      Color(0xFF1A1B22),
      Color(0xFF2C2723), // Warm copper reflection
      Color(0xFF1A1B22),
    ],
  );
}
