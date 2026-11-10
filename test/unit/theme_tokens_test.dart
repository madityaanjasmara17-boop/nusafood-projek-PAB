import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/core/constants/app_colors.dart';
import 'package:nusa_food/core/constants/app_dimens.dart';
import 'package:nusa_food/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Theme Tokens & Color Palette Verification Tests', () {
    test('1. AppColors Rempah Nusantara Palette Tokens match PRD specs', () {
      expect(AppColors.primaryTerracotta.toARGB32(), equals(0xFFE07A5F));
      expect(AppColors.deepNavySlate.toARGB32(), equals(0xFF3D405B));
      expect(AppColors.forestEmerald.toARGB32(), equals(0xFF81B29A));
      expect(AppColors.kunyitGold.toARGB32(), equals(0xFFF2CC8F));
      expect(AppColors.warmSand.toARGB32(), equals(0xFFF4F1DE));
      expect(AppColors.darkCharcoal.toARGB32(), equals(0xFF121318));
      expect(AppColors.cardObsidian.toARGB32(), equals(0xFF1A1B22));
      expect(AppColors.elevatedObsidian.toARGB32(), equals(0xFF242631));
    });

    test('2. AppDimens layout and micro-interaction tokens match PRD specs', () {
      expect(AppDimens.buttonPressedScale, equals(0.96));
      expect(AppDimens.detailHeaderHeight, equals(340.0));
      expect(AppDimens.foodCardAspectRatio, equals(4 / 3));
      expect(AppDimens.buttonHeightSm, equals(36.0));
      expect(AppDimens.buttonHeightMd, equals(48.0));
      expect(AppDimens.buttonHeightLg, equals(54.0));
      expect(AppDimens.navBarHeight, equals(72.0));
    });

    test('3. AppTheme dark and light configurations match PRD specs', () {
      final darkTheme = AppTheme.darkTheme;
      final lightTheme = AppTheme.lightTheme;

      expect(darkTheme.brightness, equals(Brightness.dark));
      expect(darkTheme.scaffoldBackgroundColor, equals(AppColors.darkCharcoal));
      expect(darkTheme.colorScheme.primary, equals(AppColors.primaryTerracotta));

      expect(lightTheme.brightness, equals(Brightness.light));
      expect(lightTheme.scaffoldBackgroundColor, equals(AppColors.warmSand));
      expect(lightTheme.colorScheme.primary, equals(AppColors.primaryTerracotta));
    });
  });
}
