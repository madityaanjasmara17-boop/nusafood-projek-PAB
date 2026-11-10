import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';
import 'package:nusa_food/logic/search_provider.dart';
import 'package:nusa_food/presentation/navigation/main_navigation_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableNavigationHub({int initialIndex = 0}) {
    final foodSource = LocalFoodSource();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(localAuthSource: LocalAuthSource()),
        ),
        ChangeNotifierProvider<FoodProvider>(
          create: (_) => FoodProvider(foodSource: foodSource),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (_) => FavoriteProvider(
            favoriteSource: LocalFavoriteSource(),
            foodSource: foodSource,
          ),
        ),
        ChangeNotifierProvider<SearchProvider>(
          create: (_) => SearchProvider(foodSource: foodSource),
        ),
      ],
      child: MaterialApp(
        home: MainNavigationScaffold(initialIndex: initialIndex),
      ),
    );
  }

  group('MainNavigationBar & NavigationScaffold Widget Tests', () {
    testWidgets('1. Renders all 4 destinations (Beranda, Cari, Favorit, Profil)', (tester) async {
      await tester.pumpWidget(buildTestableNavigationHub());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('nav_destination_0')), findsOneWidget);
      expect(find.byKey(const Key('nav_destination_1')), findsOneWidget);
      expect(find.byKey(const Key('nav_destination_2')), findsOneWidget);
      expect(find.byKey(const Key('nav_destination_3')), findsOneWidget);

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Cari'), findsOneWidget);
      expect(find.text('Favorit'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });

    testWidgets('2. Tapping tabs switches IndexedStack active view', (tester) async {
      await tester.pumpWidget(buildTestableNavigationHub(initialIndex: 0));
      await tester.pumpAndSettle();

      expect(find.text('Beranda Nusantara'), findsOneWidget);

      // Tap Cari
      await tester.tap(find.byKey(const Key('nav_destination_1')));
      await tester.pumpAndSettle();
      expect(find.text('Pencarian Kuliner'), findsOneWidget);

      // Tap Favorit
      await tester.tap(find.byKey(const Key('nav_destination_2')));
      await tester.pumpAndSettle();
      expect(find.text('Koleksi Favorit'), findsOneWidget);

      // Tap Profil
      await tester.tap(find.byKey(const Key('nav_destination_3')));
      await tester.pumpAndSettle();
      expect(find.text('Profil Pengguna'), findsOneWidget);
    });

    testWidgets('3. Curved glassmorphism container applies BackdropFilter blur', (tester) async {
      await tester.pumpWidget(buildTestableNavigationHub());
      await tester.pumpAndSettle();

      final navBarFilterFinder = find.descendant(
        of: find.byType(MainNavigationBar),
        matching: find.byType(BackdropFilter),
      );
      expect(navBarFilterFinder, findsOneWidget);

      final backdropFilter = tester.widget<BackdropFilter>(navBarFilterFinder);
      expect(backdropFilter.filter, equals(ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0)));
    });
  });
}
