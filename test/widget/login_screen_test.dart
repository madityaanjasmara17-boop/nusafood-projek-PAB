import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/presentation/screens/auth/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableLoginScreen({
    required AuthProvider authProvider,
  }) {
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

  group('LoginScreen Widget Tests', () {
    testWidgets('1. Renders all key visual elements and form fields', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login_email_field')), findsOneWidget);
      expect(find.byKey(const Key('login_password_field')), findsOneWidget);
      expect(find.byKey(const Key('login_submit_button')), findsOneWidget);
      expect(find.byKey(const Key('login_toggle_password')), findsOneWidget);
      expect(find.text('Masuk ke Nusa Food'), findsOneWidget);
    });

    testWidgets('2. Form input validation rejects empty or invalid email', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      // Submit with empty fields
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email tidak boleh kosong'), findsOneWidget);

      // Enter invalid email format
      await tester.enterText(find.byKey(const Key('login_email_field')), 'invalid-email-format');
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Format email tidak valid'), findsOneWidget);
    });

    testWidgets('3. Password visibility toggle switches obscureText between true and false', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final passwordFieldFinder = find.byKey(const Key('login_password_field'));
      TextField textField = tester.widget<TextField>(
        find.descendant(of: passwordFieldFinder, matching: find.byType(TextField)),
      );
      expect(textField.obscureText, isTrue);

      await tester.tap(find.byKey(const Key('login_toggle_password')));
      await tester.pumpAndSettle();

      textField = tester.widget<TextField>(
        find.descendant(of: passwordFieldFinder, matching: find.byType(TextField)),
      );
      expect(textField.obscureText, isFalse);
    });

    testWidgets('4. Successful login navigates to /main', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Budi Santoso',
        email: 'budi@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('login_email_field')), 'budi@nusafood.id');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'Password123');

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('MAIN_SCREEN'), findsOneWidget);
    });

    testWidgets('5. Invalid credentials display error feedback banner', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('login_email_field')), 'unregistered@nusafood.id');
      await tester.enterText(find.byKey(const Key('login_password_field')), 'WrongPass123');

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Email tidak terdaftar'), findsWidgets);
    });

    testWidgets('6. Tapping register navigation link routes to /register', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableLoginScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final registerButtonFinder = find.byKey(const Key('login_to_register_button'));
      await tester.ensureVisible(registerButtonFinder);
      await tester.pumpAndSettle();

      await tester.tap(registerButtonFinder);
      await tester.pumpAndSettle();

      expect(find.text('REGISTER_SCREEN'), findsOneWidget);
    });
  });
}
