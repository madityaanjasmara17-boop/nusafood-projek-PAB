import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/presentation/screens/auth/register_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableRegisterScreen({
    required AuthProvider authProvider,
  }) {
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

  group('RegisterScreen Widget Tests (Duplicate Email & Auto-Login)', () {
    testWidgets('1. Renders all key registration fields and submit button', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('register_name_field')), findsOneWidget);
      expect(find.byKey(const Key('register_email_field')), findsOneWidget);
      expect(find.byKey(const Key('register_password_field')), findsOneWidget);
      expect(find.byKey(const Key('register_confirm_password_field')), findsOneWidget);
      expect(find.byKey(const Key('register_submit_button')), findsOneWidget);
      expect(find.text('Daftar Akun Baru'), findsOneWidget);
    });

    testWidgets('2. Form validation flags invalid inputs', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authProvider = AuthProvider();

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Nama lengkap tidak boleh kosong'), findsOneWidget);
      expect(find.text('Email tidak boleh kosong'), findsOneWidget);
      expect(find.text('Kata sandi tidak boleh kosong'), findsOneWidget);
    });

    testWidgets('3. Duplicate email displays exact message: "Email ini telah terdaftar di perangkat ini"', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      await authSource.registerUser(
        name: 'Siti Rahma',
        email: 'siti@nusafood.id',
        password: 'Password123',
      );
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('register_name_field')), 'Siti Rahma');
      await tester.enterText(find.byKey(const Key('register_email_field')), 'siti@nusafood.id');
      await tester.enterText(find.byKey(const Key('register_password_field')), 'Password123');
      await tester.enterText(find.byKey(const Key('register_confirm_password_field')), 'Password123');

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Email ini telah terdaftar di perangkat ini'), findsWidgets);
    });

    testWidgets('4. Successful registration automatically logs in and routes to /main', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authSource = LocalAuthSource();
      final authProvider = AuthProvider(localAuthSource: authSource);

      await tester.pumpWidget(buildTestableRegisterScreen(authProvider: authProvider));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('register_name_field')), 'Ahmad Dahlan');
      await tester.enterText(find.byKey(const Key('register_email_field')), 'ahmad@nusafood.id');
      await tester.enterText(find.byKey(const Key('register_password_field')), 'Password123');
      await tester.enterText(find.byKey(const Key('register_confirm_password_field')), 'Password123');

      final submitBtn = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('MAIN_SCREEN'), findsOneWidget);
      expect(authProvider.isLoggedIn, isTrue);
      expect(authProvider.currentUser?.name, equals('Ahmad Dahlan'));
    });
  });
}
