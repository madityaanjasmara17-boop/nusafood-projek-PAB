import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/data/models/food_model.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';
import 'package:nusa_food/logic/search_provider.dart';
import 'package:nusa_food/logic/theme_provider.dart';
import 'package:nusa_food/presentation/navigation/main_navigation_bar.dart';
import 'package:nusa_food/presentation/screens/home/widgets/food_card.dart';
import 'package:nusa_food/presentation/screens/profile/profile_screen.dart';
import 'package:nusa_food/presentation/screens/search/search_screen.dart';
import 'package:nusa_food/presentation/widgets/heart_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FoodModel sampleFood1;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sampleFood1 = const FoodModel(
      id: 'test_food_1',
      name: 'Rendang Minang',
      originCity: 'Padang',
      originProvince: 'Sumatera Barat',
      islandRegion: 'Sumatera',
      category: 'Makanan Berat',
      imagePath: 'assets/images/sample1.jpg',
      rating: 4.9,
      description: 'Daging empuk berempah.',
      history: 'Warisan Minang.',
      tasteCharacteristics: ['Pedas', 'Gurih', 'Kaya Rempah'],
      ingredients: ['Daging Sapi', 'Santan'],
      recipeSteps: ['Masak santan', 'Aduk daging'],
    );
  });

  Widget buildTestableApp({
    AuthProvider? authProvider,
    FoodProvider? foodProvider,
    FavoriteProvider? favoriteProvider,
    SearchProvider? searchProvider,
    ThemeProvider? themeProvider,
    Widget? home,
  }) {
    final foodSource = LocalFoodSource();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => themeProvider ?? ThemeProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(localAuthSource: LocalAuthSource()),
        ),
        ChangeNotifierProvider<FoodProvider>(
          create: (_) => foodProvider ?? FoodProvider(foodSource: foodSource),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (_) => favoriteProvider ?? FavoriteProvider(
            favoriteSource: LocalFavoriteSource(),
            foodSource: foodSource,
          ),
        ),
        ChangeNotifierProvider<SearchProvider>(
          create: (_) => searchProvider ?? SearchProvider(foodSource: foodSource),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, currentTheme, _) {
          return MaterialApp(
            themeMode: currentTheme.themeMode,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            home: home ?? const MainNavigationScaffold(),
          );
        },
      ),
    );
  }

  group('User Request Verification Tests', () {
    testWidgets('1. Favorite button adds item to favorites for guest and logged in user',
        (tester) async {
      final favProvider = FavoriteProvider(
        favoriteSource: LocalFavoriteSource(),
      );
      favProvider.updateAvailableFoods([sampleFood1]);

      await tester.pumpWidget(
        buildTestableApp(
          favoriteProvider: favProvider,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 250,
                child: FoodCard(food: sampleFood1),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(favProvider.isFavorite(sampleFood1.id), isFalse);

      // Tap HeartButton
      final heartFinder = find.byType(HeartButton);
      expect(heartFinder, findsOneWidget);

      await tester.tap(heartFinder);
      await tester.pumpAndSettle();

      // Verified: Item is now in favorites!
      expect(favProvider.isFavorite(sampleFood1.id), isTrue);
      expect(favProvider.favoriteFoodIds.contains(sampleFood1.id), isTrue);
      expect(favProvider.favoriteFoods.length, equals(1));
    });

    testWidgets('2. SearchScreen displays back button when pushed and pops route',
        (tester) async {
      await tester.pumpWidget(
        buildTestableApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  key: const Key('open_search_button'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                  },
                  child: const Text('Open Search'),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open SearchScreen via push
      await tester.tap(find.byKey(const Key('open_search_button')));
      await tester.pumpAndSettle();

      expect(find.text('Pencarian Kuliner'), findsOneWidget);

      // Verify back button is present
      final backButton = find.byKey(const Key('search_back_button'));
      expect(backButton, findsOneWidget);

      // Tap back button
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Returned back to root!
      expect(find.byKey(const Key('open_search_button')), findsOneWidget);
    });

    testWidgets('3. Filter button opens CulinaryFilterBottomSheet and applies taste filter',
        (tester) async {
      final foodSource = LocalFoodSource();
      final foodProvider = FoodProvider(foodSource: foodSource);

      await tester.pumpWidget(
        buildTestableApp(
          foodProvider: foodProvider,
          home: const MainNavigationScaffold(initialIndex: 0),
        ),
      );
      await tester.pumpAndSettle();

      // Tap dedicated filter button
      final filterBtn = find.byKey(const Key('home_filter_button'));
      expect(filterBtn, findsOneWidget);

      await tester.tap(filterBtn);
      await tester.pumpAndSettle();

      // Verify CulinaryFilterBottomSheet is shown with Asal Daerah and Karakter Rasa
      expect(find.text('Filter Kuliner Nusantara'), findsOneWidget);
      expect(find.text('Asal Daerah / Wilayah'), findsOneWidget);
      expect(find.text('Karakter Rasa'), findsOneWidget);
      expect(find.text('Pedas'), findsWidgets);
      expect(find.text('Manis'), findsWidgets);

      // Select 'Pedas'
      await tester.tap(find.text('Pedas').first);
      await tester.pumpAndSettle();

      // Tap Terapkan Filter
      await tester.tap(find.text('Terapkan Filter'));
      await tester.pumpAndSettle();

      // Verify foodProvider has applied taste filter
      expect(foodProvider.selectedTaste, equals('Pedas'));
    });

    testWidgets('4. MainNavigationScaffold uses PageView for smooth animated transitions & swipe gesture',
        (tester) async {
      await tester.pumpWidget(buildTestableApp());
      await tester.pumpAndSettle();

      final pageViewFinder = find.byKey(const Key('main_navigation_page_view'));
      expect(pageViewFinder, findsOneWidget);
      expect(find.text('Beranda Nusantara'), findsOneWidget);

      // Tap Cari destination (index 1) which invokes _pageController.animateToPage
      await tester.tap(find.byKey(const Key('nav_destination_1')));
      await tester.pumpAndSettle();

      expect(find.text('Pencarian Kuliner'), findsOneWidget);

      // Tap Profil destination (index 3) which smoothly slides all the way to right
      await tester.tap(find.byKey(const Key('nav_destination_3')));
      await tester.pumpAndSettle();

      expect(find.text('Profil Pengguna'), findsOneWidget);

      // Swipe / Drag right from header area back to Favorit (page 2)
      await tester.dragFrom(const Offset(200, 50), const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Koleksi Favorit'), findsOneWidget);
    });

    testWidgets('5. ProfileScreen Tema Visual toggles dark and light mode',
        (tester) async {
      final themeProvider = ThemeProvider(initialMode: ThemeMode.dark);

      await tester.pumpWidget(
        buildTestableApp(
          themeProvider: themeProvider,
          home: const ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(themeProvider.isDarkMode, isTrue);
      expect(find.text('Dark Charcoal OLED (Aktif)'), findsOneWidget);

      // Scroll to ensure Tema Visual is visible
      final themeRow = find.text('Tema Visual');
      expect(themeRow, findsOneWidget);
      await tester.ensureVisible(themeRow);
      await tester.pumpAndSettle();

      await tester.tap(themeRow);
      await tester.pumpAndSettle();

      // Verified: Toggled to Light Mode!
      expect(themeProvider.isDarkMode, isFalse);
      expect(find.text('Mode Terang Warm Sand (Aktif)'), findsOneWidget);

      // Tap again to toggle back to Dark Mode
      await tester.tap(themeRow);
      await tester.pumpAndSettle();

      expect(themeProvider.isDarkMode, isTrue);
      expect(find.text('Dark Charcoal OLED (Aktif)'), findsOneWidget);
    });
  });
}
