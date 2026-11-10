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
import '../../widgets/custom_button.dart';

/// User profile screen displaying active account details, catalog statistics,
/// and secure local session termination.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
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
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(AppDimens.radiusXl), // 24dp
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x80000000),
                  blurRadius: 28,
                  offset: Offset(0, 12),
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
                    color: AppColors.primaryTerracotta.withValues(alpha: 0.12),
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
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimens.paddingSm),
                Text(
                  'Apakah Anda yakin ingin keluar? Sesi akun lokal Anda akan diakhiri.',
                  key: const Key('logout_dialog_message'),
                  style: AppTypography.bodySmall().copyWith(
                    color: AppColors.textSecondaryDark,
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
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 1.0,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDimens.borderRadiusMd,
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: AppTypography.button.copyWith(
                            color: AppColors.textPrimaryDark,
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

      // Perform local session logout & clear user-specific in-memory bookmarks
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
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final userName = user?.name.isNotEmpty == true ? user!.name : 'Penikmat Kuliner';
    final userEmail = user?.email.isNotEmpty == true ? user!.email : 'tamu@nusafood.id';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'N';

    final favoriteProvider = context.watch<FavoriteProvider>();
    final foodProvider = context.watch<FoodProvider>();

    ThemeProvider? themeProvider;
    try {
      themeProvider = context.watch<ThemeProvider>();
    } catch (_) {}

    final isThemeDark = themeProvider?.isDarkMode ?? isDark;

    final totalFavorites = favoriteProvider.favoriteFoodIds.length;
    final totalDishes = foodProvider.allFoods.isNotEmpty ? foodProvider.allFoods.length : 35;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxProfileWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
            AppDimens.paddingLg,
            AppDimens.paddingLg,
            AppDimens.paddingLg,
            100, // Safe clearance for floating glassmorphic navigation bar
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Header
              Text(
                'Profil Pengguna',
                style: AppTypography.heading1.copyWith(
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola akun lokal dan catatan jelajah rasa Nusantara',
                style: AppTypography.bodySmall().copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary,
                ),
              ),
              const SizedBox(height: AppDimens.paddingLg),

              // User Info Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.paddingLg),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.borderLight,
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar circle with Terracotta -> Kunyit gradient
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryTerracotta,
                            AppColors.kunyitGold,
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryTerracotta.withValues(alpha: 0.35),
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
                    // Name & Email Column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            key: const Key('profile_user_name'),
                            style: AppTypography.heading3.copyWith(
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textLightPrimary,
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
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textLightSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.forestEmerald.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.forestEmerald,
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Penjelajah Nusantara',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.forestEmerald,
                                    fontWeight: FontWeight.w600,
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

              const SizedBox(height: AppDimens.paddingLg),

              // Statistics Section Header
              Text(
                'Statistik Aktivitas',
                style: AppTypography.heading3.copyWith(
                  color: AppColors.textPrimaryDark,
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
                      iconColor: AppColors.kunyitGold,
                      value: '$totalDishes',
                      label: 'Katalog Kuliner',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.paddingSm),
              const Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      key: Key('profile_stat_regions'),
                      icon: Icons.explore_rounded,
                      iconColor: AppColors.forestEmerald,
                      value: '7 Wilayah',
                      label: 'Kepulauan Indonesia',
                    ),
                  ),
                  SizedBox(width: AppDimens.paddingSm),
                  Expanded(
                    child: _StatCard(
                      key: Key('profile_stat_storage'),
                      icon: Icons.security_rounded,
                      iconColor: AppColors.warmSand,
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
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.paddingSm),

              Container(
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
                  children: [
                    _SettingRow(
                      icon: isThemeDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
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
                    Divider(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : AppColors.borderLight,
                      height: 1,
                    ),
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
                borderColor: AppColors.primaryTerracotta.withValues(alpha: 0.5),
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
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.heading3.copyWith(
              color: isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary,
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
          Icon(icon, color: AppColors.textSecondaryDark, size: 22),
          const SizedBox(width: AppDimens.paddingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium().copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary,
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
