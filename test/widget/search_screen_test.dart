import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/search_provider.dart';
import 'package:nusa_food/presentation/screens/search/search_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SearchScreen renders input field, popular suggestions, and handles query',
      (tester) async {
    final foodSource = LocalFoodSource();
    final searchProvider = SearchProvider(foodSource: foodSource);
    final favProvider = FavoriteProvider(
      favoriteSource: LocalFavoriteSource(),
      foodSource: foodSource,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SearchProvider>.value(value: searchProvider),
          ChangeNotifierProvider<FavoriteProvider>.value(value: favProvider),
        ],
        child: const MaterialApp(
          home: SearchScreen(),
        ),
      ),
    );
    await tester.pump();

    // Verify title and search bar
    expect(find.text('Pencarian Kuliner'), findsOneWidget);
    expect(find.text('Cari masakan, kota, bumbu, atau pulau...'), findsOneWidget);

    // Verify Popular Suggestion Chips
    expect(find.text('Pencarian Populer'), findsOneWidget);
    expect(find.text('Rendang'), findsOneWidget);
    expect(find.text('Rawon'), findsOneWidget);
    expect(find.text('Gudeg'), findsOneWidget);
    expect(find.text('Pempek'), findsOneWidget);
    expect(find.text('Coto Makassar'), findsOneWidget);

    // Tap on popular suggestion 'Rendang'
    await tester.tap(find.text('Rendang'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(searchProvider.query, 'Rendang');
  });
}
