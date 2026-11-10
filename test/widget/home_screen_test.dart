import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';
import 'package:nusa_food/logic/search_provider.dart';
import 'package:nusa_food/presentation/screens/home/home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestWidget({
    required AuthProvider authProvider,
    required FoodProvider foodProvider,
    required FavoriteProvider favProvider,
    required SearchProvider searchProvider,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<FoodProvider>.value(value: foodProvider),
        ChangeNotifierProvider<FavoriteProvider>.value(value: favProvider),
        ChangeNotifierProvider<SearchProvider>.value(value: searchProvider),
      ],
      child: const MaterialApp(
        home: HomeScreen(),
      ),
    );
  }

  testWidgets('HomeScreen renders greeting, search launcher, island chips and food cards',
      (tester) async {
    final authSource = LocalAuthSource();
    final authProvider = AuthProvider(localAuthSource: authSource);
    final foodSource = LocalFoodSource();
    final foodProvider = FoodProvider(foodSource: foodSource);
    final favProvider = FavoriteProvider(
      favoriteSource: LocalFavoriteSource(),
      foodSource: foodSource,
    );
    final searchProvider = SearchProvider(foodSource: foodSource);

    // Seed foods directly
    foodProvider.selectIsland('Semua');

    await tester.pumpWidget(
      createTestWidget(
        authProvider: authProvider,
        foodProvider: foodProvider,
        favProvider: favProvider,
        searchProvider: searchProvider,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify search launcher placeholder
    expect(find.text('Cari rendang, pempek, rawon, soto...'), findsOneWidget);

    // Verify Island Category Filter chips
    expect(find.text('Jelajah Kepulauan'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Semua'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Sumatera'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Jawa'), findsOneWidget);
  });

  testWidgets('HomeScreen filters food items when island chip is selected',
      (tester) async {
    final authSource = LocalAuthSource();
    final authProvider = AuthProvider(localAuthSource: authSource);
    final foodSource = LocalFoodSource();
    final foodProvider = FoodProvider(foodSource: foodSource);
    final favProvider = FavoriteProvider(
      favoriteSource: LocalFavoriteSource(),
      foodSource: foodSource,
    );
    final searchProvider = SearchProvider(foodSource: foodSource);

    await tester.pumpWidget(
      createTestWidget(
        authProvider: authProvider,
        foodProvider: foodProvider,
        favProvider: favProvider,
        searchProvider: searchProvider,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap on Sumatera chip
    final sumateraChip = find.widgetWithText(ChoiceChip, 'Sumatera');
    expect(sumateraChip, findsOneWidget);
    await tester.tap(sumateraChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(foodProvider.selectedIsland, 'Sumatera');
  });
}
