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

/// Root navigation scaffold maintaining tab state via [IndexedStack]
/// and hosting the floating curved glassmorphic bottom bar.
class MainNavigationScaffold extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScaffold({
    super.key,
    this.initialIndex = 0,
  });

  /// Allows child screens (e.g. Empty State CTAs) to switch active tabs.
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

/// Curved floating glassmorphic bottom navigation bar with BackdropFilter blur.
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

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.paddingMd, // 16.0
        0,
        AppDimens.paddingMd,
        (bottomInset > 0 ? bottomInset : AppDimens.paddingSm) + 8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusXl), // 24dp
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.cardDark.withValues(alpha: 0.85)
                  : AppColors.surfaceLight.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.borderLight,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0x59000000) // 35% black
                      : Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(destinations.length, (index) {
                final item = destinations[index];
                final isSelected = currentIndex == index;
                return Expanded(
                  child: _NavBarItem(
                    key: Key('nav_destination_$index'),
                    item: item,
                    isSelected: isSelected,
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
  final VoidCallback onTap;

  const _NavBarItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? AppColors.primaryTerracotta // #E07A5F
        : AppColors.textSecondaryDark;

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
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryTerracotta.withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Icon(
                  isSelected ? item.activeIcon : item.inactiveIcon,
                  color: color,
                  size: 24,
                ),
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
