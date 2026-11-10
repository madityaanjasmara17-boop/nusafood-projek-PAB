import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/models/food_model.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/presentation/screens/detail/food_detail_screen.dart';
import 'package:nusa_food/presentation/widgets/heart_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FoodModel sampleFood;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sampleFood = const FoodModel(
      id: 'rendang_test',
      name: 'Rendang Minang',
      originCity: 'Padang',
      originProvince: 'Sumatera Barat',
      islandRegion: 'Sumatera',
      category: 'Makanan Berat',
      imagePath: 'assets/images/sample.jpg',
      rating: 4.9,
      description: 'Daging empuk dengan karamelisasi santan kelapa.',
      history: 'Sejarah panjang tradisi merantau suku Minangkabau.',
      tasteCharacteristics: ['Gurih', 'Kaya Rempah'],
      ingredients: ['Daging Sapi Pilihan', 'Kelapa Parut', 'Cabai Keriting'],
      recipeSteps: ['Tumis bumbu halus', 'Tuang santan kelapa', 'Masak perlahan hingga gelap'],
      funFact: 'Dapat bertahan berminggu-minggu tanpa bahan pengawet kimia.',
    );
  });

  testWidgets('FoodDetailScreen renders all core sections and heart button',
      (tester) async {
    final favProvider = FavoriteProvider(
      favoriteSource: LocalFavoriteSource(),
    );
    await favProvider.loadFavorites('test_user_456');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<FavoriteProvider>.value(value: favProvider),
        ],
        child: MaterialApp(
          home: FoodDetailScreen(food: sampleFood),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title and Location
    expect(find.text('Rendang Minang'), findsOneWidget);
    expect(find.text('Padang, Sumatera Barat'), findsOneWidget);
    expect(find.text('Sumatera'), findsOneWidget);
    expect(find.text('Makanan Berat'), findsOneWidget);

    // Verify Taste Characteristics
    expect(find.text('Gurih'), findsOneWidget);
    expect(find.text('Kaya Rempah'), findsOneWidget);

    // Verify Section Headers
    expect(find.text('Karakteristik & Sensasi Rasa'), findsOneWidget);
    expect(find.text('Sejarah & Filosofi Nusantara'), findsOneWidget);
    expect(find.text('Bahan Pokok & Bumbu Tradisional'), findsOneWidget);
    expect(find.text('Tata Cara Penyajian & Resep'), findsOneWidget);

    // Verify Ingredients
    expect(find.text('• Daging Sapi Pilihan'), findsOneWidget);

    // Verify Fun Fact
    expect(find.text('Tahukah Anda?'), findsOneWidget);
    expect(find.text('Dapat bertahan berminggu-minggu tanpa bahan pengawet kimia.'), findsOneWidget);

    // Verify HeartButton exists and is interactive
    expect(find.byType(HeartButton), findsOneWidget);
    await tester.tap(find.byType(HeartButton));
    await tester.pumpAndSettle();

    expect(favProvider.isFavorite('rendang_test'), isTrue);
  });
}
