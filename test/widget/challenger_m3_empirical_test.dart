import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/core/constants/app_colors.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';
import 'package:nusa_food/logic/search_provider.dart';
import 'package:nusa_food/presentation/navigation/main_navigation_bar.dart';
import 'package:nusa_food/presentation/screens/auth/login_screen.dart';
import 'package:nusa_food/presentation/screens/auth/register_screen.dart';
import 'package:nusa_food/presentation/screens/profile/profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Test fixture helper for RegisterScreen
  Widget buildTestableRegisterScreen({required AuthProvider authProvider}) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: authProvider,
      child: MaterialApp(
        initialRoute: '/register',
        routes: {
          '/register': (context) => const RegisterScreen(),
          '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
          '/main': (context) => const Scaffold(body: Text('MAIN_SCREEN')),
        },
      ),
    );
  }

  // Test fixture helper for LoginScreen
  Widget buildTestableLoginScreen({required AuthProvider authProvider}) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: authProvider,
      child: MaterialApp(
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const Scaffold(body: Text('REGISTER_SCREEN')),
          '/main': (context) => const Scaffold(body: Text('MAIN_SCREEN')),
        },
      ),
    );
  }

  // Test fixture helper for MainNavigationScaffold
  Widget buildTestableNavigationHub({
    required AuthProvider authProvider,
    required FoodProvider foodProvider,
    required FavoriteProvider favoriteProvider,
    required SearchProvider searchProvider,
    int initialIndex = 0,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<FoodProvider>.value(value: foodProvider),
        ChangeNotifierProvider<FavoriteProvider>.value(value: favoriteProvider),
        ChangeNotifierProvider<SearchProvider>.value(value: searchProvider),
      ],
      child: MaterialApp(
        initialRoute: '/main',
        routes: {
          '/main': (context) => MainNavigationScaffold(initialIndex: initialIndex),
          '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
        },
      ),
    );
  }

  // Test fixture helper for ProfileScreen isolated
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

  group('CHALLENGE 1: Registration Screen Duplicate Email & Form Behaviors', () {
    testWidgets('1.1 Exact duplicate email triggers exact error string: "Email ini telah terdaftar di perangkat ini"', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Dewi Sartika',
        email: 'dewi.sartika@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('register_name_field')), 'Dewi Sartika');
      await tester.enterText(find.byKey(const Key('register_email_field')), 'dewi.sartika@nusafood.id');
      await tester.enterText(find.byKey(const Key('register_password_field')), 'Password123');
      await tester.enterText(find.byKey(const Key('register_confirm_password_field')), 'Password123');

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Verify exact error message is rendered
      expect(find.text('Email ini telah terdaftar di perangkat ini'), findsWidgets);
      expect(authProvider.errorMessage, equals('Email ini telah terdaftar di perangkat ini'));
    });

    testWidgets('1.2 Case-insensitive duplicate email detection rejects UPPERCASE variant', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Cut Nyak Dien',
        email: 'cut.nyak@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      // Submit uppercase variant
      await tester.enterText(find.byKey(const Key('register_name_field')), 'Cut Nyak Dien Junior');
      await tester.enterText(find.byKey(const Key('register_email_field')), 'CUT.NYAK@NusaFood.ID');
      await tester.enterText(find.byKey(const Key('register_password_field')), 'Secret999');
      await tester.enterText(find.byKey(const Key('register_confirm_password_field')), 'Secret999');

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Email ini telah terdaftar di perangkat ini'), findsWidgets);
      expect(authProvider.errorMessage, equals('Email ini telah terdaftar di perangkat ini'));
      expect(authProvider.isLoggedIn, isFalse);
    });

    testWidgets('1.3 Duplicate email with untrimmed whitespace is rejected', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Tan Malaka',
        email: 'tan.malaka@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('register_name_field')), 'Tan Malaka Copy');
      await tester.enterText(find.byKey(const Key('register_email_field')), '   tan.malaka@nusafood.id   ');
      await tester.enterText(find.byKey(const Key('register_password_field')), 'Password123');
      await tester.enterText(find.byKey(const Key('register_confirm_password_field')), 'Password123');

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Email ini telah terdaftar di perangkat ini'), findsWidgets);
    });

    testWidgets('1.4 Password visibility toggles switch obscureText independently', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final passFinder = find.byKey(const Key('register_password_field'));
      final confirmFinder = find.byKey(const Key('register_confirm_password_field'));

      TextField passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      TextField confirmField = tester.widget<TextField>(
        find.descendant(of: confirmFinder, matching: find.byType(TextField)),
      );

      // Initial state: both obscured
      expect(passField.obscureText, isTrue);
      expect(confirmField.obscureText, isTrue);

      // Toggle password field visibility
      await tester.tap(find.byKey(const Key('register_toggle_password')));
      await tester.pumpAndSettle();

      passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      confirmField = tester.widget<TextField>(
        find.descendant(of: confirmFinder, matching: find.byType(TextField)),
      );
      expect(passField.obscureText, isFalse);
      expect(confirmField.obscureText, isTrue); // Confirm remains obscured

      // Toggle confirm password field visibility
      await tester.tap(find.byKey(const Key('register_toggle_confirm_password')));
      await tester.pumpAndSettle();

      passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      confirmField = tester.widget<TextField>(
        find.descendant(of: confirmFinder, matching: find.byType(TextField)),
      );
      expect(passField.obscureText, isFalse);
      expect(confirmField.obscureText, isFalse);

      // Toggle back password field
      await tester.tap(find.byKey(const Key('register_toggle_password')));
      await tester.pumpAndSettle();

      passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      expect(passField.obscureText, isTrue);
    });

    testWidgets('1.5 Successful registration auto-logins user and navigates to /main', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('register_name_field')), 'Teuku Umar');
      await tester.enterText(find.byKey(const Key('register_email_field')), 'teuku@nusafood.id');
      await tester.enterText(find.byKey(const Key('register_password_field')), 'Rencong1899');
      await tester.enterText(find.byKey(const Key('register_confirm_password_field')), 'Rencong1899');

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Navigation target reached
      expect(find.text('MAIN_SCREEN'), findsOneWidget);

      // Provider state updated
      expect(authProvider.isLoggedIn, isTrue);
      expect(authProvider.currentUser?.name, equals('Teuku Umar'));
      expect(authProvider.currentUser?.email, equals('teuku@nusafood.id'));

      // Underlying session verified
      final session = await authSource.getSession();
      expect(session.isLoggedIn, isTrue);
      expect(session.userName, equals('Teuku Umar'));
      expect(session.email, equals('teuku@nusafood.id'));
    });
  });

  group('CHALLENGE 2: Login Screen Visibility Toggle & Credential Verification', () {
    testWidgets('2.1 Password visibility toggle switches obscureText on LoginScreen', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final passFinder = find.byKey(const Key('login_password_field'));
      TextField passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      expect(passField.obscureText, isTrue);

      await tester.tap(find.byKey(const Key('login_toggle_password')));
      await tester.pumpAndSettle();

      passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      expect(passField.obscureText, isFalse);

      await tester.tap(find.byKey(const Key('login_toggle_password')));
      await tester.pumpAndSettle();

      passField = tester.widget<TextField>(
        find.descendant(of: passFinder, matching: find.byType(TextField)),
      );
      expect(passField.obscureText, isTrue);
    });

    testWidgets('2.2 Case-insensitive email login successfully authenticates', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Sultan Hasanuddin',
        email: 'hasanuddin@nusafood.id',
        password: 'AyamJantan1667',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      // Log in with UPPERCASE email
      await tester.enterText(find.byKey(const Key('login_email_field')), 'HASANUDDIN@NusaFood.ID');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'AyamJantan1667');

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('MAIN_SCREEN'), findsOneWidget);
      expect(authProvider.isLoggedIn, isTrue);
      expect(authProvider.currentUser?.name, equals('Sultan Hasanuddin'));
    });

    testWidgets('2.3 Incorrect password or unregistered email fails cleanly with error banner', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Gajah Mada',
        email: 'mada@nusafood.id',
        password: 'Palapa1336',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      // Test wrong password
      await tester.enterText(find.byKey(const Key('login_email_field')), 'mada@nusafood.id');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'WrongPassword');
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Kata sandi salah'), findsWidgets);
      expect(authProvider.isLoggedIn, isFalse);

      // Test unregistered email
      await tester.enterText(find.byKey(const Key('login_email_field')), 'unknown@nusafood.id');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'Palapa1336');
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email tidak terdaftar'), findsWidgets);
      expect(authProvider.isLoggedIn, isFalse);
    });
  });

  group('CHALLENGE 3: MainNavigationBar State Preservation & Terracotta Token', () {
    testWidgets('3.1 Tab switching preserves screen state via PageView with smooth animations', (tester) async {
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
      final searchProvider = SearchProvider(foodSource: foodSource);

      await tester.pumpWidget(buildTestableNavigationHub(
        authProvider: authProvider,
        foodProvider: foodProvider,
        favoriteProvider: favoriteProvider,
        searchProvider: searchProvider,
        initialIndex: 0,
      ));
      await tester.pumpAndSettle();

      // Verify PageView exists and holds the navigation views
      final pageViewFinder = find.byKey(const Key('main_navigation_page_view'));
      expect(pageViewFinder, findsOneWidget);
      expect(find.text('Beranda Nusantara'), findsOneWidget);

      // Switch to Cari (index 1)
      await tester.tap(find.byKey(const Key('nav_destination_1')));
      await tester.pumpAndSettle();
      expect(find.text('Pencarian Kuliner'), findsOneWidget);

      // Switch to Favorit (index 2)
      await tester.tap(find.byKey(const Key('nav_destination_2')));
      await tester.pumpAndSettle();
      expect(find.text('Koleksi Favorit'), findsOneWidget);

      // Switch to Profil (index 3)
      await tester.tap(find.byKey(const Key('nav_destination_3')));
      await tester.pumpAndSettle();
      expect(find.text('Profil Pengguna'), findsOneWidget);

      // Switch back to Beranda (index 0)
      await tester.tap(find.byKey(const Key('nav_destination_0')));
      await tester.pumpAndSettle();
      expect(find.text('Beranda Nusantara'), findsOneWidget);
    });

    testWidgets('3.2 Active tab highlight matches Terracotta #E07A5F token', (tester) async {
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
      final searchProvider = SearchProvider(foodSource: foodSource);

      await tester.pumpWidget(buildTestableNavigationHub(
        authProvider: authProvider,
        foodProvider: foodProvider,
        favoriteProvider: favoriteProvider,
        searchProvider: searchProvider,
        initialIndex: 0,
      ));
      await tester.pumpAndSettle();

      // Verify active destination 0 uses Terracotta #E07A5F
      final activeDestFinder = find.byKey(const Key('nav_destination_0'));
      final activeIcon = tester.widget<Icon>(
        find.descendant(of: activeDestFinder, matching: find.byType(Icon)),
      );
      expect(activeIcon.color, equals(const Color(0xFFE07A5F)));
      expect(activeIcon.color, equals(AppColors.primaryTerracotta));

      // Verify inactive destination 1 uses AppColors.textSecondaryDark
      final inactiveDestFinder = find.byKey(const Key('nav_destination_1'));
      final inactiveIcon = tester.widget<Icon>(
        find.descendant(of: inactiveDestFinder, matching: find.byType(Icon)),
      );
      expect(inactiveIcon.color, equals(AppColors.textSecondaryDark));

      // Now tap destination 2 (Favorit)
      await tester.tap(find.byKey(const Key('nav_destination_2')));
      await tester.pumpAndSettle();

      // Verify destination 2 is now Terracotta #E07A5F
      final newActiveIcon = tester.widget<Icon>(
        find.descendant(of: find.byKey(const Key('nav_destination_2')), matching: find.byType(Icon)),
      );
      expect(newActiveIcon.color, equals(const Color(0xFFE07A5F)));

      // Verify destination 0 is now inactive
      final oldActiveIcon = tester.widget<Icon>(
        find.descendant(of: find.byKey(const Key('nav_destination_0')), matching: find.byType(Icon)),
      );
      expect(oldActiveIcon.color, equals(AppColors.textSecondaryDark));
    });
  });

  group('CHALLENGE 4: ProfileScreen Reactive Stats & Logout Confirmation Modal Dialog', () {
    testWidgets('4.1 Profile screen displays accurate user identity and reactive stats cards', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      final user = await authSource.registerUser(
        name: 'Raden Ajeng Kartini',
        email: 'kartini@nusafood.id',
        password: 'HabisGelap1911',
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

      // Pre-populate favorites for this user
      await favoriteSource.addFavorite(userId: user.id, foodId: 'food-001');
      await favoriteSource.addFavorite(userId: user.id, foodId: 'food-002');
      await favoriteSource.addFavorite(userId: user.id, foodId: 'food-003');
      await favoriteProvider.loadFavorites(user.id);
      expect(favoriteProvider.favoriteFoodIds.length, equals(3));

      await tester.pumpWidget(buildTestableProfileScreen(
        authProvider: authProvider,
        favoriteProvider: favoriteProvider,
        foodProvider: foodProvider,
      ));
      await tester.pumpAndSettle();

      // Identity inspection
      expect(find.byKey(const Key('profile_user_name')), findsOneWidget);
      expect(find.text('Raden Ajeng Kartini'), findsOneWidget);
      expect(find.byKey(const Key('profile_user_email')), findsOneWidget);
      expect(find.text('kartini@nusafood.id'), findsOneWidget);

      // Stats cards verification
      expect(find.byKey(const Key('profile_stat_favorites')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Favorit Tersimpan'), findsOneWidget);

      expect(find.byKey(const Key('profile_stat_catalog')), findsOneWidget);
      expect(find.text('35'), findsOneWidget);
      expect(find.text('Katalog Kuliner'), findsOneWidget);

      expect(find.byKey(const Key('profile_stat_regions')), findsOneWidget);
      expect(find.text('7 Wilayah'), findsOneWidget);

      expect(find.byKey(const Key('profile_stat_storage')), findsOneWidget);
      expect(find.text('100% Offline'), findsOneWidget);
    });

    testWidgets('4.2 Logout confirmation dialog displays exact strings: ("Keluar dari Nusa Food?", "Apakah Anda yakin ingin keluar?", "Batal", "Keluar")', (tester) async {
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

      // Check dialog presence and EXACT localized text requirements
      expect(find.byKey(const Key('logout_dialog_title')), findsOneWidget);
      expect(find.text('Keluar dari Nusa Food?'), findsOneWidget);

      expect(find.byKey(const Key('logout_dialog_message')), findsOneWidget);
      expect(
        find.textContaining('Apakah Anda yakin ingin keluar?'),
        findsOneWidget,
      );

      expect(find.byKey(const Key('logout_cancel_button')), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      expect(find.byKey(const Key('logout_confirm_button')), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
    });

    testWidgets('4.3 Tapping "Batal" dismisses dialog without logging out', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Tuanku Imam Bonjol',
        email: 'bonjol@nusafood.id',
        password: 'Padri1821',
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

      // Tap "Batal"
      final cancelBtn = find.byKey(const Key('logout_cancel_button'));
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();

      // Dialog dismissed
      expect(find.byKey(const Key('logout_dialog_title')), findsNothing);

      // Session remains active
      expect(authProvider.isLoggedIn, isTrue);
      expect(authProvider.currentUser?.name, equals('Tuanku Imam Bonjol'));
      expect(find.text('LOGIN_SCREEN'), findsNothing);
    });

    testWidgets('4.4 Tapping "Keluar" resets session, clears favorites, and redirects to /login', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      final user = await authSource.registerUser(
        name: 'Pattimura',
        email: 'pattimura@nusafood.id',
        password: 'Saparua1817',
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

      await favoriteSource.addFavorite(userId: user.id, foodId: 'food-001');
      await favoriteProvider.loadFavorites(user.id);
      expect(favoriteProvider.favoriteFoodIds.isNotEmpty, isTrue);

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

      // Tap "Keluar" confirm button
      final confirmBtn = find.byKey(const Key('logout_confirm_button'));
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Dialog dismissed and navigated to /login
      expect(find.text('LOGIN_SCREEN'), findsOneWidget);

      // Session and favorites completely reset
      expect(authProvider.isLoggedIn, isFalse);
      expect(authProvider.currentUser, isNull);
      expect(favoriteProvider.favoriteFoodIds.isEmpty, isTrue);

      // Verify underlying storage session is wiped
      final session = await authSource.getSession();
      expect(session.isLoggedIn, isFalse);
      expect(session.userId, isNull);
    });
  });
}
