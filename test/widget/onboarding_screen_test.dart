import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/presentation/screens/onboarding/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableOnboarding() {
    return MaterialApp(
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const Scaffold(body: Text('LOGIN_SCREEN')),
      },
    );
  }

  group('OnboardingScreen Widget Tests', () {
    testWidgets('1. Displays initial slide (Slide 1: 35+ Kuliner Tradisional Nusantara)', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      expect(find.text('35+ Kuliner Tradisional Nusantara'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);
    });

    testWidgets('2. Swiping PageView advances through all 3 slides', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      // Swipe to slide 2
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Kisah Sejarah & Filosofi Rempah'), findsOneWidget);

      // Swipe to slide 3
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Resep & Favorit 100% Offline'), findsOneWidget);
      expect(find.text('Mulai Jelajah'), findsOneWidget);
    });

    testWidgets('3. Tapping Skip ("Lewati") saves onboarding_completed and navigates to /login', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('onboarding_skip_button')));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_completed'), isTrue);
      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
    });

    testWidgets('4. Tapping Next on Slide 3 ("Mulai Jelajah") saves onboarding_completed and navigates to /login', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(buildTestableOnboarding());
      await tester.pumpAndSettle();

      // Slide 1 -> 2
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('Kisah Sejarah & Filosofi Rempah'), findsOneWidget);

      // Slide 2 -> 3
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Resep & Favorit 100% Offline'), findsOneWidget);

      // Slide 3 -> Finish
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_completed'), isTrue);
      expect(find.text('LOGIN_SCREEN'), findsOneWidget);
    });
  });
}
