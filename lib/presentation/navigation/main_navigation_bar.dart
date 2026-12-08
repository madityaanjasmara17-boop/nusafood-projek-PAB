import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/utils/responsive_utils.dart';
import '../../logic/auth_provider.dart';
import '../../logic/favorite_provider.dart';
import '../../logic/food_provider.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/profile/profile_screen.dart';

/// Navigation destination data model.
class NavigationDestinationItem {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;

  const NavigationDestinationItem({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
  });
}

/// Root navigation scaffold maintaining tab state via [PageView]
/// and hosting the floating curved glassmorphic bottom bar.
class MainNavigationScaffold extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScaffold({
    super.key,
    this.initialIndex = 0,
  });

  /// Allows child screens (e.g. Empty State CTAs, Header Avatar) to switch active tabs.
  static void navigateToTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainNavigationScaffoldState>();
    if (state != null) {
      state._onDestinationSelected(index);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => MainNavigationScaffold(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  @override
  State<MainNavigationScaffold> createState() => _MainNavigationScaffoldState();
}

class _MainNavigationScaffoldState extends State<MainNavigationScaffold> {
  late int _currentIndex;
  late final PageController _pageController;

  static const List<NavigationDestinationItem> _destinations = [
    NavigationDestinationItem(
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
      label: 'Beranda',
    ),
    NavigationDestinationItem(
      activeIcon: Icons.search_rounded,
      inactiveIcon: Icons.search_outlined,
      label: 'Cari',
    ),
    NavigationDestinationItem(
      activeIcon: Icons.favorite_rounded,
      inactiveIcon: Icons.favorite_border_rounded,
      label: 'Favorit',
    ),
    NavigationDestinationItem(
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
      label: 'Profil',
    ),
  ];

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _destinations.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncInitialState();
    });
  }

  void _syncInitialState() {
    if (!mounted) return;
    try {
      final auth = context.read<AuthProvider>();
      final fav = context.read<FavoriteProvider>();
      final food = context.read<FoodProvider>();

      if (food.allFoods.isNotEmpty) {
        fav.updateAvailableFoods(food.allFoods);
      }
      final userId = (auth.currentUser != null && auth.currentUser!.id.isNotEmpty)
          ? auth.currentUser!.id
          : 'guest_user';
      if (fav.currentUserId != userId) {
        fav.loadFavorites(userId);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.lightImpact();
    setState(() {
      _currentIndex = index;
    });
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onPageChanged(int index) {
    if (_currentIndex != index) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Enables fluid scrolling behind translucent bottom bar
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxContentWidth),
          child: PageView(
            key: const Key('main_navigation_page_view'),
            controller: _pageController,
            onPageChanged: _onPageChanged,
            physics: const BouncingScrollPhysics(),
            children: _screens,
          ),
        ),
      ),
      bottomNavigationBar: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ResponsiveUtils.maxNavBarWidth),
          child: MainNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onDestinationSelected,
            destinations: _destinations,
          ),
        ),
      ),
    );
  }
}

/// Curved floating glassmorphic bottom navigation bar with BackdropFilter blur
/// and live favorite count indicator.
class MainNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavigationDestinationItem> destinations;

  const MainNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.destinations = const [
      NavigationDestinationItem(
        activeIcon: Icons.home_rounded,
        inactiveIcon: Icons.home_outlined,
        label: 'Beranda',
      ),
      NavigationDestinationItem(
        activeIcon: Icons.search_rounded,
        inactiveIcon: Icons.search_outlined,
        label: 'Cari',
      ),
      NavigationDestinationItem(
        activeIcon: Icons.favorite_rounded,
        inactiveIcon: Icons.favorite_border_rounded,
        label: 'Favorit',
      ),
      NavigationDestinationItem(
        activeIcon: Icons.person_rounded,
        inactiveIcon: Icons.person_outline_rounded,
        label: 'Profil',
      ),
    ],
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    int favoriteCount = 0;
    try {
      favoriteCount = context.watch<FavoriteProvider>().favoriteCount;
    } catch (_) {}

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.paddingMd,
        0,
        AppDimens.paddingMd,
        (bottomInset > 0 ? bottomInset : AppDimens.paddingSm) + 8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.cardDark.withValues(alpha: 0.88)
                  : AppColors.surfaceLight.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : AppColors.borderLight,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0x66000000)
                      : Colors.black.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(destinations.length, (index) {
                final item = destinations[index];
                final isSelected = currentIndex == index;
                final badgeCount =
                    (index == 2 && favoriteCount > 0) ? favoriteCount : 0;
                return Expanded(
                  child: _NavBarItem(
                    key: Key('nav_destination_$index'),
                    item: item,
                    isSelected: isSelected,
                    isDark: isDark,
                    badgeCount: badgeCount,
                    onTap: () => onTap(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final NavigationDestinationItem item;
  final bool isSelected;
  final bool isDark;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavBarItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.isDark,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final inactiveColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textLightSecondary;
    final color = isSelected ? AppColors.primaryTerracotta : inactiveColor;

    return Semantics(
      label: item.label,
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primaryTerracotta.withValues(alpha: 0.12),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryTerracotta.withValues(alpha: 0.16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    ),
                    child: Icon(
                      isSelected ? item.activeIcon : item.inactiveIcon,
                      color: color,
                      size: 24,
                    ),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: 6,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTerracotta,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark
                                ? AppColors.cardDark
                                : AppColors.surfaceLight,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                  letterSpacing: 0.2,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
