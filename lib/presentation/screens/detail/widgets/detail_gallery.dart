import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';

/// Horizontal dish gallery with interactive full-screen lightbox (Pertemuan 12).
///
/// Renders each gallery photo inside a bordered [ClipRRect] card. Remote `http`
/// URLs are loaded with [CachedNetworkImage] (including `placeholder` and
/// `errorWidget`), while bundled local asset paths render offline via
/// [Image.asset]. Tapping any thumbnail opens a zoomable full-screen preview.
class DetailGallery extends StatelessWidget {
  /// List of image URLs or local asset paths to display in the gallery.
  final List<String> imageSources;

  /// Title of the dish shown as the lightbox caption.
  final String dishName;

  /// Creates a [DetailGallery] widget.
  const DetailGallery({
    super.key,
    required this.imageSources,
    required this.dishName,
  });

  bool _isNetworkSource(String src) =>
      src.startsWith('http://') || src.startsWith('https://');

  void _showFullScreen(BuildContext context, String source, int index) {
    HapticFeedback.lightImpact();
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.90),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: _buildImage(
                        source,
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: MediaQuery.of(context).size.height * 0.55,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.kunyitGold.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '$dishName • Foto ${index + 1}/${imageSources.length}',
                      style: AppTypography.labelSmall().copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  tooltip: 'Tutup Pratinjau',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.65),
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImage(
    String source, {
    required double width,
    required double height,
    BoxFit fit = BoxFit.cover,
  }) {
    if (_isNetworkSource(source)) {
      return CachedNetworkImage(
        imageUrl: source,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => Container(
          width: width,
          height: height,
          color: AppColors.primaryTerracotta.withValues(alpha: 0.10),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.primaryTerracotta,
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: width,
          height: height,
          color: AppColors.cardObsidian,
          child: const Icon(
            Icons.broken_image_rounded,
            color: AppColors.kunyitGold,
            size: 30,
          ),
        ),
      );
    }

    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: AppColors.cardObsidian,
        child: const Icon(
          Icons.restaurant_rounded,
          color: AppColors.kunyitGold,
          size: 30,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageSources.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.12) : AppColors.borderLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Divider(color: borderColor, height: 1),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Galeri',
              style: AppTypography.titleMedium().copyWith(
                color: primaryText,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            Text(
              '${imageSources.length} foto',
              style: AppTypography.labelSmall().copyWith(
                color: AppColors.primaryTerracotta,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 112,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: imageSources.length,
            itemBuilder: (context, index) {
              final src = imageSources[index];
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  key: Key('detail_gallery_item_$index'),
                  onTap: () => _showFullScreen(context, src, index),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primaryTerracotta
                            .withValues(alpha: isDark ? 0.45 : 0.35),
                        width: 1.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.30 : 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          _buildImage(src, width: 126, height: 112),
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.zoom_out_map_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.touch_app_rounded,
              size: 14,
              color: secondaryText,
            ),
            const SizedBox(width: 5),
            Text(
              'Tap untuk memperbesar',
              style: AppTypography.bodySmall().copyWith(
                fontSize: 12,
                color: secondaryText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
