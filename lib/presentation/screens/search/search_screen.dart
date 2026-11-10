import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/search_provider.dart';
import '../home/widgets/food_card.dart';

/// Real-time Smart Search Screen complying with GDD Section 3.4:
/// - 300ms Debounce algorithm for smooth 60 FPS typing
/// - Multi-parameter filtering matching Name, City, Province, Island, and Ingredients
/// - Interactive popular suggestion chips (Rendang, Rawon, Gudeg, Pempek, Coto Makassar)
/// - Elegant empty results state with suggestions
/// - 2-Column responsive culinary grid with Hero photo transitions
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _applySuggestion(String suggestion) {
    HapticFeedback.lightImpact();
    _textController.text = suggestion;
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    context.read<SearchProvider>().searchImmediate(suggestion);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Consumer<SearchProvider>(
          builder: (context, searchProvider, _) {
            final query = searchProvider.query;
            final isSearching = searchProvider.isSearching;
            final hasSearched = searchProvider.hasSearched;
            final results = searchProvider.searchResults;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxContentWidth),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                // 1. Search Header with Luxury TextField
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (Navigator.canPop(context)) ...[
                              IconButton(
                                key: const Key('search_back_button'),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.cardObsidian
                                        : AppColors.surfaceLightSecondary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.1)
                                          : AppColors.borderLight,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.warmSand
                                        : AppColors.textLightPrimary,
                                  ),
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pop(context);
                                },
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                'Pencarian Kuliner',
                                style: AppTypography.headlineMedium().copyWith(
                                  color: isDark
                                      ? AppColors.textDarkPrimary
                                      : AppColors.textLightPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Search Input Field Container
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.cardObsidian : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _focusNode.hasFocus
                                  ? AppColors.primaryTerracotta
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : AppColors.borderLight),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _textController,
                            focusNode: _focusNode,
                            style: AppTypography.bodyMedium().copyWith(
                              color: isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary,
                              fontSize: 14.5,
                            ),
                            cursorColor: AppColors.primaryTerracotta,
                            textInputAction: TextInputAction.search,
                            onChanged: (val) {
                              searchProvider.onQueryChanged(val);
                            },
                            onSubmitted: (val) {
                              searchProvider.searchImmediate(val);
                            },
                            decoration: InputDecoration(
                              hintText: 'Cari masakan, kota, bumbu, atau pulau...',
                              hintStyle: AppTypography.bodyMedium().copyWith(
                                color: isDark
                                    ? AppColors.textDarkSecondary.withValues(alpha: 0.6)
                                    : AppColors.textLightSecondary,
                                fontSize: 13.5,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.primaryTerracotta,
                                size: 22,
                              ),
                              suffixIcon: query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.textDarkSecondary,
                                      ),
                                      onPressed: () {
                                        _textController.clear();
                                        searchProvider.clearQuery();
                                      },
                                    )
                                  : (isSearching
                                      ? const Padding(
                                          padding: EdgeInsets.all(12.0),
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                AppColors.primaryTerracotta,
                                              ),
                                            ),
                                          ),
                                        )
                                      : null),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Popular Suggestion Chips Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.trending_up_rounded,
                              size: 16,
                              color: AppColors.kunyitGold,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Pencarian Populer',
                              style: AppTypography.labelSmall().copyWith(
                                color: AppColors.kunyitGold,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: SearchProvider.popularSuggestions.map((tag) {
                            final isCurrentTag =
                                query.trim().toLowerCase() == tag.toLowerCase();

                            return InkWell(
                              onTap: () => _applySuggestion(tag),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isCurrentTag
                                      ? AppColors.primaryTerracotta
                                      : AppColors.cardObsidian,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isCurrentTag
                                        ? AppColors.primaryTerracotta
                                        : Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: AppTypography.labelSmall().copyWith(
                                    color: isCurrentTag
                                        ? Colors.white
                                        : AppColors.textDarkPrimary,
                                    fontWeight: isCurrentTag
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 12)),

                // 3. Results Section
                if (query.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.manage_search_rounded,
                            size: 64,
                            color: AppColors.textDarkSecondary.withValues(alpha: 0.35),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Jelajah Aneka Rasa',
                            style: AppTypography.titleMedium().copyWith(
                              color: AppColors.textDarkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              'Ketik nama makanan, kota asal, bumbu, atau pilih tag populer di atas.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySmall().copyWith(
                                color: AppColors.textDarkSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  )
                else if (results.isEmpty && hasSearched && !isSearching)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.cardObsidian,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.ramen_dining_outlined,
                                  size: 40,
                                  color: AppColors.primaryTerracotta.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Kuliner Tidak Ditemukan',
                              style: AppTypography.titleMedium().copyWith(
                                color: AppColors.textDarkPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tidak ada hidangan yang cocok dengan kata kunci "$query". Coba periksa ejaan atau gunakan saran pencarian populer.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySmall().copyWith(
                                color: AppColors.textDarkSecondary,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveUtils.getGridCrossAxisCount(context),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: ResponsiveUtils.getGridChildAspectRatio(context),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final food = results[index];
                          return FoodCard(food: food);
                        },
                        childCount: results.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
        ),
      ),
    );
  }
}
