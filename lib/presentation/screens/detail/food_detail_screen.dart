import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../data/models/food_model.dart';
import '../../../logic/auth_provider.dart';
import '../../../logic/favorite_provider.dart';
import '../../../logic/food_provider.dart';
import 'widgets/detail_gallery.dart';
import 'widgets/detail_header.dart';
import 'widgets/detail_info.dart';

/// Displays complete culinary details, recipes, and a zoomable dish gallery.
///
/// Follows the modular 3-section DetailScreen architecture (Pertemuan 11 & 12):
/// - [DetailHeader]: parallax hero photo, frosted back/copy buttons, and
///   animated favorite toggle.
/// - [DetailInfo]: structured 3-row metadata (`Icons.place`,
///   `Icons.calendar_month`, `Icons.restaurant_rounded`), expandable
///   description, cultural history, interactive ingredients/steps checklists,
///   and cooking mode launcher.
/// - [DetailGallery]: horizontal gallery supporting [CachedNetworkImage] and
///   local assets with full-screen zoom preview.
class FoodDetailScreen extends StatefulWidget {
  /// Dish to display on this screen.
  final FoodModel? food;

  /// Creates a [FoodDetailScreen] for [food].
  const FoodDetailScreen({super.key, this.food});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};
  final Set<int> _completedSteps = <int>{};

  Future<void> _copyRecipeToClipboard(FoodModel item) async {
    HapticFeedback.lightImpact();
    final buffer = StringBuffer()
      ..writeln('${item.name} (${item.originCity}, ${item.originProvince})')
      ..writeln('Kategori: ${item.category} • Rating: ${item.rating}/5.0')
      ..writeln('Jam Sajian: ${item.servingHours}')
      ..writeln()
      ..writeln('Bahan-bahan:')
      ..writeln(item.ingredients.map((e) => '- $e').join('\n'))
      ..writeln()
      ..writeln('Cara Membuat:')
      ..writeln(
        item.recipeSteps
            .asMap()
            .entries
            .map((e) => '${e.key + 1}. ${e.value}')
            .join('\n'),
      )
      ..writeln()
      ..writeln('— Disalin dari Nusa Food');

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.forestEmerald,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Resep ${item.name} disalin ke papan klip'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleToggleFavorite(
    BuildContext context,
    FavoriteProvider favProvider,
    FoodModel item,
  ) async {
    if (favProvider.currentUserId == null ||
        favProvider.currentUserId!.isEmpty) {
      final auth = context.read<AuthProvider>();
      final uid =
          (auth.currentUser != null && auth.currentUser!.id.isNotEmpty)
              ? auth.currentUser!.id
              : 'guest_user';
      await favProvider.loadFavorites(uid);
    }
    await favProvider.toggleFavorite(item);
    if (!context.mounted) return;

    final isNowFav = favProvider.isFavorite(item.id);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isNowFav
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isNowFav ? AppColors.heartActive : Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isNowFav
                    ? '${item.name} disimpan ke Favorit'
                    : '${item.name} dihapus dari Favorit',
              ),
            ),
          ],
        ),
        action: !isNowFav
            ? SnackBarAction(
                label: 'Batalkan',
                textColor: AppColors.kunyitGold,
                onPressed: favProvider.undoRemoveFavorite,
              )
            : null,
      ),
    );
  }

  List<String> _buildGallerySources(
    FoodModel item,
    List<FoodModel> relatedFoods,
  ) {
    final sources = <String>[
      item.imagePath,
      ...item.galleryUrls,
      ...relatedFoods.take(3).map((e) => e.imagePath),
    ];
    return sources.where((s) => s.trim().isNotEmpty).toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final primaryText =
        isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;
    final elevatedBg =
        isDark ? AppColors.elevatedObsidian : AppColors.surfaceLightSecondary;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.07) : AppColors.borderLight;

    if (widget.food == null) {
      return Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: scaffoldBg,
          title: const Text('Detail Kuliner'),
        ),
        body: Center(
          child: Text(
            'Informasi kuliner tidak ditemukan',
            style: TextStyle(color: secondaryText),
          ),
        ),
      );
    }

    final item = widget.food!;
    List<FoodModel> relatedFoods = const [];
    try {
      relatedFoods =
          context.read<FoodProvider>().getRelatedFoods(item, limit: 6);
    } catch (_) {}

    final gallerySources = _buildGallerySources(item, relatedFoods);

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ResponsiveUtils.maxDetailWidth,
          ),
          child: Consumer<FavoriteProvider>(
            builder: (context, favProvider, _) {
              final isFav = favProvider.isFavorite(item.id);

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // 1. Modular DetailHeader (Pertemuan 11 & 12)
                  DetailHeader(
                    food: item,
                    isFavorite: isFav,
                    onCopyRecipe: () => _copyRecipeToClipboard(item),
                    onToggleFavorite: () =>
                        _handleToggleFavorite(context, favProvider, item),
                  ),

                  // 2. Modular DetailInfo + DetailGallery + Related Dishes
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DetailInfo(
                            food: item,
                            checkedIngredients: _checkedIngredients,
                            completedSteps: _completedSteps,
                            onToggleIngredient: (idx) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (_checkedIngredients.contains(idx)) {
                                  _checkedIngredients.remove(idx);
                                } else {
                                  _checkedIngredients.add(idx);
                                }
                              });
                            },
                            onToggleStep: (idx) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (_completedSteps.contains(idx)) {
                                  _completedSteps.remove(idx);
                                } else {
                                  _completedSteps.add(idx);
                                }
                              });
                            },
                          ),

                          // 3. Modular DetailGallery with Full-Screen Zoom (Pertemuan 12)
                          DetailGallery(
                            imageSources: gallerySources,
                            dishName: item.name,
                          ),

                          // 4. Related Dishes Horizontal Strip
                          if (relatedFoods.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              'Hidangan Serupa dari Nusantara',
                              style: AppTypography.titleMedium().copyWith(
                                color: primaryText,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 148,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: relatedFoods.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (ctx, index) {
                                  final rel = relatedFoods[index];
                                  return InkWell(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              FoodDetailScreen(food: rel),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 155,
                                      decoration: BoxDecoration(
                                        color: cardBg,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: borderColor),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            height: 84,
                                            width: double.infinity,
                                            child: Image.asset(
                                              rel.imagePath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                color: elevatedBg,
                                                child: const Icon(
                                                  Icons.restaurant_rounded,
                                                  color: AppColors.kunyitGold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  rel.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTypography
                                                          .labelMedium()
                                                      .copyWith(
                                                    color: primaryText,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  rel.originProvince,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      AppTypography.bodySmall()
                                                          .copyWith(
                                                    color: secondaryText,
                                                    fontSize: 10.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
