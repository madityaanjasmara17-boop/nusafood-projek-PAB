import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';
import 'package:nusa_food/presentation/screens/profile/profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableProfileScreen({
    required AuthProvider authProvider,
    required FavoriteProvider favoriteProvider,
    required FoodProvider foodProvider,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<FavoriteProvider>.value(value: favoriteProvider),
        ChangeNotifierProvider<FoodProvider>.value(value: foodProvider),
      ],
      child: MaterialApp(
        home: const ProfileScreen(),
        routes: {
          '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
        },
      ),
    );
  }

  group('ProfileScreen Widget Tests (User Info, Stats & Logout Modal)', () {
    testWidgets('1. Displays user name, email, and activity statistics cards', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Dewi Lestari',
        email: 'dewi@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);
      await authProvider.checkSession();

      final foodSource = LocalFoodSource();
      final foodProvider = FoodProvider(foodSource: foodSource);
      final favoriteSource = LocalFavoriteSource();
      final favoriteProvider = FavoriteProvider(
        favoriteSource: favoriteSource,
        foodSource: foodSource,
      );

      await tester.pumpWidget(buildTestableProfileScreen(
        authProvider: authProvider,
        favoriteProvider: favoriteProvider,
        foodProvider: foodProvider,
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_user_name')), findsOneWidget);
      expect(find.text('Dewi Lestari'), findsOneWidget);
      expect(find.byKey(const Key('profile_user_email')), findsOneWidget);
      expect(find.text('dewi@nusafood.id'), findsOneWidget);

      expect(find.byKey(const Key('profile_stat_favorites')), findsOneWidget);
      expect(find.byKey(const Key('profile_stat_catalog')), findsOneWidget);
      expect(find.byKey(const Key('profile_stat_regions')), findsOneWidget);
      expect(find.byKey(const Key('profile_stat_storage')), findsOneWidget);

      expect(find.text('7 Wilayah'), findsOneWidget);
      expect(find.text('100% Offline'), findsOneWidget);
    });

    testWidgets('2. Logout modal dialog opens with cancel and confirm actions', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      final authProvider = AuthProvider(localAuthSource: authSource);
      final foodSource = LocalFoodSource();
      final foodProvider = FoodProvider(foodSource: foodSource);
      final favoriteSource = LocalFavoriteSource();
      final favoriteProvider = FavoriteProvider(
        favoriteSource: favoriteSource,
        foodSource: foodSource,
      );

      await tester.pumpWidget(buildTestableProfileScreen(
        authProvider: authProvider,
        favoriteProvider: favoriteProvider,
        foodProvider: foodProvider,
      ));
      await tester.pumpAndSettle();

      final logoutBtn = find.byKey(const Key('profile_logout_button'));
      await tester.ensureVisible(logoutBtn);
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('logout_dialog_title')), findsOneWidget);
      expect(find.text('Keluar dari Nusa Food?'), findsOneWidget);
      expect(find.byKey(const Key('logout_dialog_message')), findsOneWidget);
      expect(find.byKey(const Key('logout_cancel_button')), findsOneWidget);
      expect(find.byKey(const Key('logout_confirm_button')), findsOneWidget);

      // Tap Batal closes dialog
      await tester.tap(find.byKey(const Key('logout_cancel_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('logout_dialog_title')), findsNothing);
    });

    testWidgets('3. Confirming logout terminates session and navigates to /login', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Dewi Lestari',
        email: 'dewi@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);
      await authProvider.checkSession();
      expect(authProvider.isLoggedIn, isTrue);

      final foodSource = LocalFoodSource();
      final foodProvider = FoodProvider(foodSource: foodSource);
      final favoriteSource = LocalFavoriteSource();
      final favoriteProvider = FavoriteProvider(
        favoriteSource: favoriteSource,
        foodSource: foodSource,
      );

      await tester.pumpWidget(buildTestableProfileScreen(
        authProvider: authProvider,
        favoriteProvider: favoriteProvider,
        foodProvider: foodProvider,
      ));
      await tester.pumpAndSettle();

      final logoutBtn = find.byKey(const Key('profile_logout_button'));
      await tester.ensureVisible(logoutBtn);
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      // Tap Keluar confirm button
      await tester.tap(find.byKey(const Key('logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
      expect(authProvider.isLoggedIn, isFalse);
    });
  });
}
