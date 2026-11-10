import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/data/models/food_model.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';
import 'package:nusa_food/presentation/screens/favorites/favorites_screen.dart';
import 'package:nusa_food/presentation/screens/home/widgets/food_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FoodModel sampleFood;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sampleFood = const FoodModel(
      id: 'food_fav_1',
      name: 'Pempek Palembang',
      originCity: 'Palembang',
      originProvince: 'Sumatera Selatan',
      islandRegion: 'Sumatera',
      category: 'Jajanan Khas',
      imagePath: 'assets/images/sample.jpg',
      rating: 4.8,
      description: 'Pempek ikan tenggiri disajikan dengan cuko pedas manis.',
      history: 'Diciptakan oleh komunitas Tionghoa dan lokal di tepian Sungai Musi.',
      tasteCharacteristics: ['Gurih', 'Kenyal', 'Asam Manis Pedas'],
      ingredients: ['Ikan Tenggiri', 'Tepung Sagu', 'Gula Batok'],
      recipeSteps: ['Haluskan ikan', 'Campur sagu', 'Rebus dan goreng'],
      funFact: 'Nama pempek berasal dari panggilan Apek penjualnya.',
    );
  });

  testWidgets('FavoritesScreen displays empty state when no bookmarks exist',
      (tester) async {
    final foodSource = LocalFoodSource();
    final favProvider = FavoriteProvider(
      favoriteSource: LocalFavoriteSource(),
    );
    final foodProvider = FoodProvider(foodSource: foodSource);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<FavoriteProvider>.value(value: favProvider),
          ChangeNotifierProvider<FoodProvider>.value(value: foodProvider),
        ],
        child: const MaterialApp(
          home: FavoritesScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Koleksi Favorit'), findsOneWidget);
    expect(find.text('0 Hidangan'), findsOneWidget);
    expect(find.text('Belum Ada Favorit'), findsOneWidget);
    expect(find.text('Jelajah Kuliner'), findsOneWidget);
  });

  testWidgets('FavoritesScreen displays food cards when items are bookmarked',
      (tester) async {
    final foodSource = LocalFoodSource();
    final favProvider = FavoriteProvider(
      favoriteSource: LocalFavoriteSource(),
    );
    final foodProvider = FoodProvider(foodSource: foodSource);

    await favProvider.loadFavorites('test_user_789');
    favProvider.updateAvailableFoods([sampleFood]);
    await favProvider.toggleFavorite(sampleFood);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<FavoriteProvider>.value(value: favProvider),
          ChangeNotifierProvider<FoodProvider>.value(value: foodProvider),
        ],
        child: const MaterialApp(
          home: FavoritesScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('1 Hidangan'), findsOneWidget);
    expect(find.byType(FoodCard), findsOneWidget);
    expect(find.text('Pempek Palembang'), findsOneWidget);
  });
}
