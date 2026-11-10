import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/presentation/screens/splash/splash_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableApp({
    required AuthProvider authProvider,
  }) {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: authProvider,
      child: MaterialApp(
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/onboarding': (context) => const Scaffold(body: Text('ONBOARDING_SCREEN')),
          '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
          '/main': (context) => const Scaffold(body: Text('MAIN_SCREEN')),
        },
      ),
    );
  }

  group('SplashScreen Session & Onboarding Routing Widget Tests', () {
    testWidgets('1. First-time launch routes to /onboarding when onboarding_completed is false', (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': false});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableApp(authProvider: authProvider));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('ONBOARDING_SCREEN'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('2. Unauthenticated user with completed onboarding routes to /login', (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableApp(authProvider: authProvider));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });

    testWidgets('3. Authenticated session routes directly to /main', (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'isLoggedIn': true,
        'currentUserId': 'user_budi_01',
        'userName': 'Budi Santoso',
        'email': 'budi@nusafood.id',
        'nusa_food_local_users_store': '[{"id":"user_budi_01","name":"Budi Santoso","email":"budi@nusafood.id","passwordHash":"hash123","createdAt":"2026-11-10T12:00:00.000"}]',
      });
      final authProvider = AuthProvider(localAuthSource: LocalAuthSource());

      await tester.pumpWidget(buildTestableApp(authProvider: authProvider));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('MAIN_SCREEN'), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });
  });
}
