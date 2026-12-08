import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';
import '../../../logic/food_provider.dart';
import '../../../logic/theme_provider.dart';
import '../../widgets/batik_pattern_painter.dart';
import '../../widgets/custom_button.dart';

/// User profile screen displaying active account details, "Paspor Rasa Nusantara"
/// island stamp tracker, catalog statistics, theme toggle, and secure logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const List<String> _passportRegions = [
    'Sumatera',
    'Jawa',
    'Kalimantan',
    'Sulawesi',
    'Bali & NT',
    'Maluku & Papua',
  ];

  String _getExplorerRank(int favoriteCount) {
    if (favoriteCount >= 15) return 'Maestro Kuliner';
    if (favoriteCount >= 8) return 'Kurator Rasa';
    if (favoriteCount >= 3) return 'Pecinta Rempah';
    return 'Penjelajah Nusantara';
  }

  bool _hasRegionStamp(Set<String> collectedRegions, String region) {
    final lower = region.toLowerCase();
    return collectedRegions.any((r) {
      final rl = r.toLowerCase();
      if (lower == 'bali & nt') {
        return rl.contains('bali') || rl.contains('nusa tenggara');
      }
      return rl == lower;
    });
  }

  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary;

    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(AppDimens.paddingLg),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.borderLight,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTerracotta.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.primaryTerracotta,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppDimens.paddingMd),
                Text(
                  'Keluar dari Nusa Food?',
                  key: const Key('logout_dialog_title'),
                  style: AppTypography.heading3.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.paddingSm),
                Text(
                  'Apakah Anda yakin ingin keluar? Sesi akun lokal Anda akan diakhiri.',
                  key: const Key('logout_dialog_message'),
                  style: AppTypography.bodySmall().copyWith(
                    color: secondaryText,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.paddingLg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('logout_cancel_button'),
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.16)
                                : AppColors.borderLight,
                            width: 1.0,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDimens.borderRadiusMd,
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: AppTypography.button.copyWith(
                            color: primaryText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingSm),
                    Expanded(
                      child: ElevatedButton(
                        key: const Key('logout_confirm_button'),
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: AppColors.primaryTerracotta,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDimens.borderRadiusMd,
                          ),
                        ),
                        child: Text(
                          'Keluar',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      final authProvider = context.read<AuthProvider>();
      final favoriteProvider = context.read<FavoriteProvider>();

      await authProvider.logout();
      favoriteProvider.clear();

      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardDark : AppColors.surfaceLight;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.borderLight;

    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final userName =
        user?.name.isNotEmpty == true ? user!.name : 'Penikmat Kuliner';
    final userEmail =
        user?.email.isNotEmpty == true ? user!.email : 'tamu@nusafood.id';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'N';

    final favoriteProvider = context.watch<FavoriteProvider>();
    final foodProvider = context.watch<FoodProvider>();

    ThemeProvider? themeProvider;
    try {
      themeProvider = context.watch<ThemeProvider>();
    } catch (_) {}

    final isThemeDark = themeProvider?.isDarkMode ?? isDark;

    final totalFavorites = favoriteProvider.favoriteFoodIds.length;
    final totalDishes =
        foodProvider.allFoods.isNotEmpty ? foodProvider.allFoods.length : 35;
    final collectedRegions =
        favoriteProvider.favoriteFoods.map((f) => f.islandRegion).toSet();
    final stampsUnlocked = _passportRegions
        .where((r) => _hasRegionStamp(collectedRegions, r))
        .length;
    final explorerRank = _getExplorerRank(totalFavorites);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ResponsiveUtils.maxProfileWidth,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.paddingLg,
                AppDimens.paddingLg,
                AppDimens.paddingLg,
                110,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Screen Header
                  Text(
                    'Profil Pengguna',
                    style: AppTypography.heading1.copyWith(
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kelola akun lokal dan catatan jelajah rasa Nusantara',
                    style: AppTypography.bodySmall().copyWith(
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingLg),

                  // User Info Card with subtle Batik Kawung heritage overlay
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                        border: Border.all(color: borderColor, width: 1.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.3 : 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: BatikKawungPainter(
                                color: (isDark
                                        ? AppColors.kunyitGold
                                        : AppColors.primaryTerracotta)
                                    .withValues(alpha: 0.05),
                                spacing: 38,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppDimens.paddingLg),
                            child: Row(
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.primaryTerracotta,
                                        AppColors.kunyitGoldDark,
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryTerracotta
                                            .withValues(alpha: 0.35),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      initial,
                                      style: AppTypography.heading2.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.paddingMd),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        userName,
                                        key: const Key('profile_user_name'),
                                        style: AppTypography.heading3.copyWith(
                                          color: primaryText,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        userEmail,
                                        key: const Key('profile_user_email'),
                                        style: AppTypography.bodySmall().copyWith(
                                          color: secondaryText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.forestEmerald
                                              .withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(
                                            AppDimens.radiusSm,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.verified_rounded,
                                              color: isDark
                                                  ? AppColors.forestEmeraldLight
                                                  : AppColors.forestEmeraldDark,
                                              size: 13,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              explorerRank,
                                              style: AppTypography.caption
                                                  .copyWith(
                                                color: isDark
                                                    ? AppColors
                                                        .forestEmeraldLight
                                                    : AppColors
                                                        .forestEmeraldDark,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimens.paddingLg),

                  // Paspor Rasa Nusantara Stamp Tracker
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimens.paddingMd),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.card_membership_rounded,
                                  size: 18,
                                  color: AppColors.primaryTerracotta,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Paspor Rasa Nusantara',
                                  style: AppTypography.titleSmall().copyWith(
                                    color: primaryText,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '$stampsUnlocked/${_passportRegions.length} Stempel',
                              style: AppTypography.labelSmall().copyWith(
                                color: AppColors.primaryTerracotta,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Simpan hidangan favorit dari tiap kepulauan untuk melengkapi stempel jelajah Anda.',
                          style: AppTypography.bodySmall().copyWith(
                            color: secondaryText,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: stampsUnlocked / _passportRegions.length,
                            minHeight: 6,
                            backgroundColor: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : AppColors.warmSandDark,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primaryTerracotta,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: _passportRegions.map((region) {
                            final unlocked =
                                _hasRegionStamp(collectedRegions, region);
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? AppColors.forestEmerald
                                        .withValues(alpha: 0.16)
                                    : (isDark
                                        ? AppColors.elevatedObsidian
                                        : AppColors.surfaceLightSecondary),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: unlocked
                                      ? AppColors.forestEmerald
                                      : borderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    unlocked
                                        ? Icons.check_circle_rounded
                                        : Icons.lock_outline_rounded,
                                    size: 13,
                                    color: unlocked
                                        ? (isDark
                                            ? AppColors.forestEmeraldLight
                                            : AppColors.forestEmeraldDark)
                                        : secondaryText.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    region,
                                    style: AppTypography.labelSmall().copyWith(
                                      color: unlocked
                                          ? (isDark
                                              ? AppColors.forestEmeraldLight
                                              : AppColors.forestEmeraldDark)
                                          : secondaryText,
                                      fontWeight: unlocked
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimens.paddingLg),

                  // Statistics Section Header
                  Text(
                    'Statistik Aktivitas',
                    style: AppTypography.heading3.copyWith(
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),

                  // Statistics 2x2 Grid
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile_stat_favorites'),
                          icon: Icons.favorite_rounded,
                          iconColor: AppColors.primaryTerracotta,
                          value: '$totalFavorites',
                          label: 'Favorit Tersimpan',
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingSm),
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile_stat_catalog'),
                          icon: Icons.restaurant_menu_rounded,
                          iconColor: isDark
                              ? AppColors.kunyitGold
                              : AppColors.kunyitGoldDark,
                          value: '$totalDishes',
                          label: 'Katalog Kuliner',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.paddingSm),
                  Row(
                    children: [
                      const Expanded(
                        child: _StatCard(
                          key: Key('profile_stat_regions'),
                          icon: Icons.explore_rounded,
                          iconColor: AppColors.forestEmerald,
                          value: '7 Wilayah',
                          label: 'Kepulauan Indonesia',
                        ),
                      ),
                      const SizedBox(width: AppDimens.paddingSm),
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile_stat_storage'),
                          icon: Icons.security_rounded,
                          iconColor: isDark
                              ? AppColors.warmSand
                              : AppColors.deepNavySlate,
                          value: '100% Offline',
                          label: 'Enkripsi SHA-256',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimens.paddingXl),

                  // Settings & Info Section
                  Text(
                    'Pengaturan & Informasi',
                    style: AppTypography.heading3.copyWith(
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingSm),

                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      border: Border.all(color: borderColor, width: 1.0),
                    ),
                    child: Column(
                      children: [
                        _SettingRow(
                          icon: isThemeDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          title: 'Tema Visual',
                          subtitle: isThemeDark
                              ? 'Dark Charcoal OLED (Aktif)'
                              : 'Mode Terang Warm Sand (Aktif)',
                          onTap: () {
                            HapticFeedback.lightImpact();
                            themeProvider?.toggleTheme();
                          },
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isThemeDark ? 'Gelap' : 'Terang',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primaryTerracotta,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Switch.adaptive(
                                value: !isThemeDark,
                                activeTrackColor: AppColors.primaryTerracotta,
                                onChanged: (_) {
                                  HapticFeedback.lightImpact();
                                  themeProvider?.toggleTheme();
                                },
                              ),
                            ],
                          ),
                        ),
                        Divider(color: borderColor, height: 1),
                        _SettingRow(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Panduan Awal Aplikasi',
                          subtitle: 'Lihat kembali pengenalan Nusa Food',
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.pushNamed(context, '/onboarding');
                          },
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: secondaryText,
                          ),
                        ),
                        Divider(color: borderColor, height: 1),
                        const _SettingRow(
                          icon: Icons.info_outline_rounded,
                          title: 'Versi Aplikasi',
                          subtitle: 'Nusa Food v1.0.0 (Build Produksi)',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimens.paddingXl),

                  // Logout Button
                  CustomButton(
                    key: const Key('profile_logout_button'),
                    text: 'Keluar dari Akun',
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.primaryTerracotta,
                      size: 20,
                    ),
                    variant: CustomButtonVariant.outline,
                    textColor: AppColors.primaryTerracotta,
                    borderColor:
                        AppColors.primaryTerracotta.withValues(alpha: 0.5),
                    onPressed: () => _showLogoutConfirmationDialog(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingMd),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.borderLight,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.heading3.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textLightPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textLightSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingMd,
        vertical: 14,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textLightSecondary,
            size: 22,
          ),
          const SizedBox(width: AppDimens.paddingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium().copyWith(
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textLightPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textLightSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          child: content,
        ),
      );
    }
    return content;
  }
}
