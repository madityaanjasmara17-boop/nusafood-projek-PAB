import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../logic/search_provider.dart';
import '../home/widgets/food_card.dart';

/// Real-time Smart Search Screen with:
/// - Full Light & Dark theme fidelity
/// - 300ms Debounce + instant multi-parameter matching (Name, City, Province, Island, Taste, Ingredients)
/// - Recent search history chips with clear action
/// - Interactive popular suggestions & quick spice/taste discovery tags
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
    _focusNode = FocusNode()
      ..addListener(() {
        if (mounted) setState(() {});
      });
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
    final primaryText =
        isDark ? AppColors.textDarkPrimary : AppColors.textLightPrimary;
    final secondaryText =
        isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary;
    final cardBg = isDark ? AppColors.cardObsidian : AppColors.surfaceLight;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.borderLight;
    final goldAccent = isDark ? AppColors.kunyitGold : AppColors.kunyitGoldDark;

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
            final recentSearches = searchProvider.recentSearches;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ResponsiveUtils.maxContentWidth,
                ),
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
                                            : AppColors.surfaceLight,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: borderColor),
                                      ),
                                      child: Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 18,
                                        color: primaryText,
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
                                    style:
                                        AppTypography.headlineLarge().copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 23,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Search Input Field Container
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _focusNode.hasFocus
                                      ? AppColors.primaryTerracotta
                                      : borderColor,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _focusNode.hasFocus
                                        ? AppColors.primaryTerracotta
                                            .withValues(alpha: 0.14)
                                        : Colors.black.withValues(
                                            alpha: isDark ? 0.25 : 0.06,
                                          ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _textController,
                                focusNode: _focusNode,
                                style: AppTypography.bodyMedium().copyWith(
                                  color: primaryText,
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
                                  hintText:
                                      'Cari masakan, kota, bumbu, atau pulau...',
                                  hintStyle: AppTypography.bodyMedium().copyWith(
                                    color: secondaryText,
                                    fontSize: 13.5,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: AppColors.primaryTerracotta,
                                    size: 22,
                                  ),
                                  suffixIcon: query.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                            color: secondaryText,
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
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                          Color>(
                                                    AppColors.primaryTerracotta,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : null),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.trending_up_rounded,
                                  size: 16,
                                  color: goldAccent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Pencarian Populer',
                                  style: AppTypography.labelSmall().copyWith(
                                    color: goldAccent,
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
                              children:
                                  SearchProvider.popularSuggestions.map((tag) {
                                final isCurrentTag =
                                    query.trim().toLowerCase() ==
                                        tag.toLowerCase();

                                return InkWell(
                                  onTap: () => _applySuggestion(tag),
                                  borderRadius: BorderRadius.circular(20),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCurrentTag
                                          ? AppColors.primaryTerracotta
                                          : cardBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isCurrentTag
                                            ? AppColors.primaryTerracotta
                                            : borderColor,
                                      ),
                                    ),
                                    child: Text(
                                      tag,
                                      style: AppTypography.labelSmall().copyWith(
                                        color: isCurrentTag
                                            ? Colors.white
                                            : primaryText,
                                        fontWeight: isCurrentTag
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            // Recent Searches (when available & query empty)
                            if (query.isEmpty && recentSearches.isNotEmpty) ...[
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.history_rounded,
                                        size: 16,
                                        color: secondaryText,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Terakhir Dicari',
                                        style:
                                            AppTypography.labelSmall().copyWith(
                                          color: secondaryText,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      searchProvider.clearRecentSearches();
                                    },
                                    child: Text(
                                      'Hapus Semua',
                                      style:
                                          AppTypography.labelSmall().copyWith(
                                        color: AppColors.primaryTerracotta,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: recentSearches.map((term) {
                                  return InputChip(
                                    label: Text(
                                      term,
                                      style: AppTypography.labelSmall().copyWith(
                                        color: primaryText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    backgroundColor: cardBg,
                                    side: BorderSide(color: borderColor),
                                    deleteIcon: Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: secondaryText,
                                    ),
                                    onPressed: () => _applySuggestion(term),
                                    onDeleted: () => searchProvider
                                        .removeRecentSearch(term),
                                  );
                                }).toList(),
                              ),
                            ],

                            // Quick Spice & Flavor Discovery (when query empty)
                            if (query.isEmpty) ...[
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Icon(
                                    Icons.spa_rounded,
                                    size: 16,
                                    color: isDark
                                        ? AppColors.forestEmeraldLight
                                        : AppColors.forestEmeraldDark,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Cari Berdasarkan Rasa & Bahan',
                                    style: AppTypography.labelSmall().copyWith(
                                      color: isDark
                                          ? AppColors.forestEmeraldLight
                                          : AppColors.forestEmeraldDark,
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
                                children:
                                    SearchProvider.quickSpiceTags.map((spice) {
                                  return InkWell(
                                    onTap: () => _applySuggestion(spice),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.forestEmerald
                                            .withValues(
                                          alpha: isDark ? 0.14 : 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: AppColors.forestEmerald
                                              .withValues(alpha: 0.30),
                                        ),
                                      ),
                                      child: Text(
                                        spice,
                                        style:
                                            AppTypography.labelSmall().copyWith(
                                          color: isDark
                                              ? AppColors.forestEmeraldLight
                                              : AppColors.forestEmeraldDark,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 12)),

                    // 3. Results Count Banner
                    if (query.isNotEmpty && results.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: Text(
                            'Ditemukan ${results.length} hidangan untuk "$query"',
                            style: AppTypography.bodySmall().copyWith(
                              color: secondaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                    // 4. Results Section
                    if (query.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 36,
                              vertical: 20,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 82,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: cardBg,
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Icon(
                                    Icons.manage_search_rounded,
                                    size: 40,
                                    color: AppColors.primaryTerracotta
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Jelajah Aneka Rasa',
                                  style: AppTypography.titleMedium().copyWith(
                                    color: primaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Ketik nama makanan, kota asal, bumbu, rasa, atau pilih tag populer di atas.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySmall().copyWith(
                                    color: secondaryText,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 100),
                              ],
                            ),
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
                                  width: 82,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: cardBg,
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.ramen_dining_outlined,
                                      size: 40,
                                      color: AppColors.primaryTerracotta
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Kuliner Tidak Ditemukan',
                                  style: AppTypography.titleMedium().copyWith(
                                    color: primaryText,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tidak ada hidangan yang cocok dengan kata kunci "$query". Coba periksa ejaan atau gunakan saran pencarian populer.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySmall().copyWith(
                                    color: secondaryText,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton(
                                  onPressed: () {
                                    _textController.clear();
                                    searchProvider.clearQuery();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        AppColors.primaryTerracotta,
                                    side: const BorderSide(
                                      color: AppColors.primaryTerracotta,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Hapus Kata Kunci'),
                                ),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:
                                ResponsiveUtils.getGridCrossAxisCount(context),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio:
                                ResponsiveUtils.getGridChildAspectRatio(context),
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
