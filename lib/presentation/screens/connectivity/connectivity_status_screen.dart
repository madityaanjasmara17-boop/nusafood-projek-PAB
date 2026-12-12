import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/connectivity_provider.dart';

/// Displays real-time internet connectivity status using `connectivity_plus`.
///
/// Implements the Pertemuan 9 "Check Internet Connection" specification with a
/// clear cloud-check (green) vs. cloud-off (red) indicator, live network type
/// label, manual re-check button, and offline-first culinary catalog guarantee.
class ConnectivityStatusScreen extends StatefulWidget {
  /// Creates a [ConnectivityStatusScreen].
  const ConnectivityStatusScreen({super.key});

  @override
  State<ConnectivityStatusScreen> createState() =>
      _ConnectivityStatusScreenState();
}

class _ConnectivityStatusScreenState extends State<ConnectivityStatusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        context.read<ConnectivityProvider>().checkNow();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.borderLight;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        title: Text(
          'Status Koneksi Internet',
          style: AppTypography.titleLarge().copyWith(
            color: primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: primaryText,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<ConnectivityProvider>(
        builder: (context, connectivity, _) {
          final isConnected = connectivity.isConnected;
          final statusColor =
              isConnected ? const Color(0xFF2E9E5B) : AppColors.errorRed;
          final statusHeadline = isConnected
              ? 'Terhubung ke Internet'
              : 'Tidak Ada Koneksi Internet';
          final statusDescription = isConnected
              ? 'Perangkat Anda aktif terhubung melalui ${connectivity.connectionLabel}. Gambar galeri daring dan fitur berbagi siap digunakan.'
              : 'Perangkat sedang luring. Jangan khawatir, seluruh 35 katalog kuliner, resep tradisional, dan daftar favorit Nusa Food tetap dapat diakses 100% offline.';

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ResponsiveUtils.maxProfileWidth,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppDimens.paddingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // Animated Cloud Status Emblem (Pertemuan 9)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      width: 176,
                      height: 176,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor.withValues(alpha: isDark ? 0.14 : 0.10),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.45),
                          width: 2.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.22),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            isConnected
                                ? Icons.cloud_done_rounded
                                : Icons.cloud_off_rounded,
                            key: const Key('connectivity_status_icon'),
                            size: 86,
                            color: statusColor,
                          ),
                          Positioned(
                            bottom: 24,
                            right: 26,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: cardBg,
                                  width: 2.5,
                                ),
                              ),
                              child: Icon(
                                isConnected
                                    ? Icons.check_rounded
                                    : Icons.close_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Live Status Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            connectivity.connectionLabel,
                            key: const Key('connectivity_type_label'),
                            style: AppTypography.labelSmall().copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      statusHeadline,
                      key: const Key('connectivity_headline'),
                      textAlign: TextAlign.center,
                      style: AppTypography.heading2.copyWith(
                        color: primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      statusDescription,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium().copyWith(
                        color: secondaryText,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Action Button: Manual Refresh
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        key: const Key('connectivity_refresh_button'),
                        onPressed: connectivity.isChecking
                            ? null
                            : () async {
                                HapticFeedback.lightImpact();
                                await connectivity.checkNow();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTerracotta,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppDimens.borderRadiusMd,
                          ),
                        ),
                        icon: connectivity.isChecking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.refresh_rounded, size: 20),
                        label: Text(
                          connectivity.isChecking
                              ? 'Memeriksa Koneksi...'
                              : 'Periksa Ulang Koneksi',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Info Card: Offline-First Readiness
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.offline_bolt_rounded,
                                color: AppColors.forestEmerald,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Dukungan Arsitektur Offline-First',
                                style: AppTypography.titleSmall().copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _InfoBullet(
                            text: 'Pemantauan jaringan real-time menggunakan pustaka connectivity_plus.',
                            color: secondaryText,
                          ),
                          const SizedBox(height: 6),
                          _InfoBullet(
                            text: 'Izin android.permission.INTERNET aktif di AndroidManifest.xml untuk pemuatan galeri.',
                            color: secondaryText,
                          ),
                          const SizedBox(height: 6),
                          _InfoBullet(
                            text: 'Seluruh resep, foto lokal, dan akun SHA-256 tetap berjalan mulus tanpa kuota.',
                            color: secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoBullet extends StatelessWidget {
  final String text;
  final Color color;

  const _InfoBullet({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(
            Icons.circle,
            size: 6,
            color: AppColors.primaryTerracotta,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall().copyWith(
              color: color,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
