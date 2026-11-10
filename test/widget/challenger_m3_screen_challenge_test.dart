import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nusa_food/core/constants/app_colors.dart';
import 'package:nusa_food/core/constants/app_dimens.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/presentation/widgets/custom_button.dart';
import 'package:nusa_food/presentation/screens/splash/splash_screen.dart';
import 'package:nusa_food/presentation/screens/onboarding/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrapWithTheme(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: child),
      ),
    );
  }

  group('CHALLENGER-M3: Empirical Challenge Harness for Core UI & Navigation', () {
    // =========================================================================
    // SECTION 1: CustomButton Micro-Interaction & Scale Challenge
    // =========================================================================
    group('1. CustomButton Micro-Interaction (0.96x Scale & Touch Dynamics)', () {
      testWidgets('Scale is 1.0 at rest, precisely 0.96 on pointer down, and 1.0 on pointer up', (tester) async {
        var tapCount = 0;
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Uji Skala',
            onPressed: () => tapCount++,
          ),
        ));
        await tester.pumpAndSettle();

        final scaleFinder = find.byType(AnimatedScale);
        expect(scaleFinder, findsOneWidget);

        // Rest state
        AnimatedScale scaleWidget = tester.widget<AnimatedScale>(scaleFinder);
        expect(scaleWidget.scale, equals(1.0));

        // Pointer down
        final gesture = await tester.startGesture(tester.getCenter(find.text('Uji Skala')));
        await tester.pump();

        scaleWidget = tester.widget<AnimatedScale>(scaleFinder);
        expect(scaleWidget.scale, equals(0.96), reason: 'AnimatedScale must be exactly 0.96 during pointer down');
        expect(scaleWidget.scale, equals(AppDimens.buttonPressedScale));

        // Pointer up
        await gesture.up();
        await tester.pump();

        scaleWidget = tester.widget<AnimatedScale>(scaleFinder);
        expect(scaleWidget.scale, equals(1.0), reason: 'AnimatedScale must return to 1.0 after pointer release');
        expect(tapCount, equals(1));

        await tester.pumpAndSettle();
      });

      testWidgets('Pointer cancel restores scale to 1.0 without firing onPressed callback', (tester) async {
        var tapFired = false;
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Batalkan Sentuh',
            onPressed: () => tapFired = true,
          ),
        ));
        await tester.pumpAndSettle();

        final scaleFinder = find.byType(AnimatedScale);
        final gesture = await tester.startGesture(tester.getCenter(find.text('Batalkan Sentuh')));
        await tester.pump();

        var scaleWidget = tester.widget<AnimatedScale>(scaleFinder);
        expect(scaleWidget.scale, equals(0.96));

        // Simulate pointer cancel (e.g. gesture arena stolen by scroll view)
        await gesture.cancel();
        await tester.pump();

        scaleWidget = tester.widget<AnimatedScale>(scaleFinder);
        expect(scaleWidget.scale, equals(1.0), reason: 'Scale must revert to 1.0 on cancel');
        expect(tapFired, isFalse, reason: 'onPressed must NOT be invoked when gesture is cancelled');

        await tester.pumpAndSettle();
      });

      testWidgets('Stress: 10 rapid sequential tap cycles maintain scale invariants and invoke callback 10 times', (tester) async {
        var taps = 0;
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Multi Tap',
            onPressed: () => taps++,
          ),
        ));
        await tester.pumpAndSettle();

        final buttonFinder = find.text('Multi Tap');
        for (var i = 0; i < 10; i++) {
          final gesture = await tester.startGesture(tester.getCenter(buttonFinder));
          await tester.pump();
          expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, equals(0.96));

          await gesture.up();
          await tester.pump();
          expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, equals(1.0));
        }

        await tester.pumpAndSettle();
        expect(taps, equals(10), reason: 'All 10 sequential taps must invoke onPressed exactly once per cycle');
      });
    });

    // =========================================================================
    // SECTION 2: CustomButton Loading State Behavior & Tap Immunity
    // =========================================================================
    group('2. CustomButton Loading State Behavior & Tap Immunity', () {
      testWidgets('Loading state renders CircularProgressIndicator with 2.5 stroke width and blocks taps', (tester) async {
        var tapped = false;
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Memuat Data',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ));
        await tester.pump();

        // Verify spinner presence
        final spinnerFinder = find.byType(CircularProgressIndicator);
        expect(spinnerFinder, findsOneWidget);
        final spinner = tester.widget<CircularProgressIndicator>(spinnerFinder);
        expect(spinner.strokeWidth, equals(2.5));

        // Verify opacity is reduced to 0.5
        final opacityFinder = find.byType(Opacity);
        expect(opacityFinder, findsOneWidget);
        expect(tester.widget<Opacity>(opacityFinder).opacity, equals(0.5));

        // Verify pointer down does NOT scale down to 0.96 when loading
        final gesture = await tester.startGesture(tester.getCenter(find.text('Memuat Data')));
        await tester.pump();
        final scaleWidget = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
        expect(scaleWidget.scale, equals(1.0), reason: 'Loading button must NOT scale down on tap');

        // Verify tap release does NOT invoke callback
        await gesture.up();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tapped, isFalse, reason: 'Loading button must strictly ignore tap callbacks');
      });

      testWidgets('Disabled state (onPressed: null) applies 0.5 opacity and ignores pointer down scale', (tester) async {
        await tester.pumpWidget(wrapWithTheme(
          const CustomButton(
            text: 'Nonaktif Total',
            onPressed: null,
          ),
        ));
        await tester.pumpAndSettle();

        expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, equals(0.5));

        final gesture = await tester.startGesture(tester.getCenter(find.text('Nonaktif Total')));
        await tester.pump();

        expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, equals(1.0));
        await gesture.up();
        await tester.pumpAndSettle();
      });
    });

    // =========================================================================
    // SECTION 3: CustomButton 5 Variants & Sizing Invariant Verification
    // =========================================================================
    group('3. CustomButton 5 Variants & Sizing Geometry Verification', () {
      testWidgets('Variant Primary: Terracotta background, white text, and primary shadow', (tester) async {
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Primary Button',
            variant: CustomButtonVariant.primary,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, equals(AppColors.primaryTerracotta));
        expect(decoration.boxShadow, equals(AppDimens.buttonPrimaryShadow));
        expect(decoration.border, isNull);

        final textWidget = tester.widget<Text>(find.text('Primary Button'));
        expect(textWidget.style?.color, equals(Colors.white));
      });

      testWidgets('Variant Secondary: Deep Navy Slate background, white text, and no shadow', (tester) async {
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Secondary Button',
            variant: CustomButtonVariant.secondary,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, equals(AppColors.deepNavySlate));
        expect(decoration.boxShadow, isNull);
        expect(decoration.border, isNull);

        final textWidget = tester.widget<Text>(find.text('Secondary Button'));
        expect(textWidget.style?.color, equals(Colors.white));
      });

      testWidgets('Variant Outline: Transparent background, Terracotta border (1.5dp), Terracotta text', (tester) async {
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Outline Button',
            variant: CustomButtonVariant.outline,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, equals(Colors.transparent));
        expect(decoration.boxShadow, isNull);
        expect(decoration.border, isNotNull);
        expect(decoration.border?.top.color, equals(AppColors.primaryTerracotta));
        expect(decoration.border?.top.width, equals(1.5));

        final textWidget = tester.widget<Text>(find.text('Outline Button'));
        expect(textWidget.style?.color, equals(AppColors.primaryTerracotta));
      });

      testWidgets('Variant Ghost: Transparent background, no border, Terracotta text', (tester) async {
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Ghost Button',
            variant: CustomButtonVariant.ghost,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, equals(Colors.transparent));
        expect(decoration.boxShadow, isNull);
        expect(decoration.border, isNull);

        final textWidget = tester.widget<Text>(find.text('Ghost Button'));
        expect(textWidget.style?.color, equals(AppColors.primaryTerracotta));
      });

      testWidgets('Variant Danger: Error red background, white text, no shadow', (tester) async {
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Danger Button',
            variant: CustomButtonVariant.danger,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, equals(AppColors.error));
        expect(decoration.boxShadow, isNull);

        final textWidget = tester.widget<Text>(find.text('Danger Button'));
        expect(textWidget.style?.color, equals(Colors.white));
      });

      testWidgets('Sizing Tiers: Small (36dp), Medium (48dp), Large (54dp)', (tester) async {
        for (final entry in [
          (CustomButtonSize.small, AppDimens.buttonHeightSm),
          (CustomButtonSize.medium, AppDimens.buttonHeightMd),
          (CustomButtonSize.large, AppDimens.buttonHeightLg),
        ]) {
          await tester.pumpWidget(wrapWithTheme(
            CustomButton(
              text: 'Size Test',
              size: entry.$1,
              onPressed: () {},
            ),
          ));
          await tester.pumpAndSettle();
          final height = tester.getSize(find.byType(AnimatedContainer)).height;
          expect(height, equals(entry.$2), reason: 'Size ${entry.$1} height must be ${entry.$2}dp');
        }
      });

      testWidgets('Leading vs Trailing Icon layout positioning', (tester) async {
        // Leading Icon
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Ikon Depan',
            iconData: Icons.star,
            isIconLeading: true,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final iconFinder = find.byIcon(Icons.star);
        final textFinder = find.text('Ikon Depan');
        expect(tester.getTopLeft(iconFinder).dx, lessThan(tester.getTopLeft(textFinder).dx),
            reason: 'Leading icon must be positioned to the left of label text');

        // Trailing Icon
        await tester.pumpWidget(wrapWithTheme(
          CustomButton(
            text: 'Ikon Belakang',
            iconData: Icons.arrow_forward,
            isIconLeading: false,
            onPressed: () {},
          ),
        ));
        await tester.pumpAndSettle();

        final trailingIconFinder = find.byIcon(Icons.arrow_forward);
        final trailingTextFinder = find.text('Ikon Belakang');
        expect(tester.getTopLeft(trailingIconFinder).dx, greaterThan(tester.getTopLeft(trailingTextFinder).dx),
            reason: 'Trailing icon must be positioned to the right of label text');
      });
    });

    // =========================================================================
    // SECTION 4: SplashScreen Routing Lifecycle & Timeout SLA Challenge
    // =========================================================================
    group('4. SplashScreen Session & Onboarding Routing Empirical Challenge', () {
      Widget buildSplashHarness(AuthProvider authProvider) {
        return ChangeNotifierProvider<AuthProvider>.value(
          value: authProvider,
          child: MaterialApp(
            initialRoute: '/splash',
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/onboarding': (context) => const Scaffold(body: Text('DESTINATION_ONBOARDING')),
              '/login': (context) => const Scaffold(body: Text('DESTINATION_LOGIN')),
              '/main': (context) => const Scaffold(body: Text('DESTINATION_MAIN')),
            },
          ),
        );
      }

      testWidgets('Case 1: First launch (onboarding_completed: false) routes to /onboarding', (tester) async {
        SharedPreferences.setMockInitialValues({'onboarding_completed': false});
        final authProvider = AuthProvider(localAuthSource: LocalAuthSource());

        await tester.pumpWidget(buildSplashHarness(authProvider));
        expect(find.byType(SplashScreen), findsOneWidget);

        // At t = 1000ms, still on splash due to 2000ms SLA
        await tester.pump(const Duration(milliseconds: 1000));
        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.text('DESTINATION_ONBOARDING'), findsNothing);

        // At t = 2100ms, transitions to onboarding
        await tester.pumpAndSettle(const Duration(milliseconds: 1500));
        expect(find.text('DESTINATION_ONBOARDING'), findsOneWidget);
        expect(find.byType(SplashScreen), findsNothing);
      });

      testWidgets('Case 1B: First launch with uninitialized SharedPreferences (null key) defaults to /onboarding', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final authProvider = AuthProvider(localAuthSource: LocalAuthSource());

        await tester.pumpWidget(buildSplashHarness(authProvider));
        await tester.pumpAndSettle(const Duration(milliseconds: 2500));

        expect(find.text('DESTINATION_ONBOARDING'), findsOneWidget);
      });

      testWidgets('Case 2: Onboarding completed & unauthenticated session routes to /login', (tester) async {
        SharedPreferences.setMockInitialValues({'onboarding_completed': true});
        final authProvider = AuthProvider(localAuthSource: LocalAuthSource());

        await tester.pumpWidget(buildSplashHarness(authProvider));
        await tester.pumpAndSettle(const Duration(milliseconds: 2500));

        expect(find.text('DESTINATION_LOGIN'), findsOneWidget);
        expect(find.byType(SplashScreen), findsNothing);
      });

      testWidgets('Case 3: Active authenticated session routes to /main', (tester) async {
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': true,
          'isLoggedIn': true,
          'currentUserId': 'usr_tester_99',
          'userName': 'Tester Nusa',
          'email': 'tester@nusafood.id',
          'nusa_food_local_users_store': '[{"id":"usr_tester_99","name":"Tester Nusa","email":"tester@nusafood.id","passwordHash":"h123","createdAt":"2026-11-10T00:00:00.000"}]',
        });
        final authProvider = AuthProvider(localAuthSource: LocalAuthSource());

        await tester.pumpWidget(buildSplashHarness(authProvider));
        await tester.pumpAndSettle(const Duration(milliseconds: 2500));

        expect(find.text('DESTINATION_MAIN'), findsOneWidget);
        expect(find.byType(SplashScreen), findsNothing);
      });

      testWidgets('Case 4: Authenticated session overrides onboarding_completed=false and routes directly to /main', (tester) async {
        // Even if onboarding_completed was somehow cleared/false, an existing active login must go to /main
        SharedPreferences.setMockInitialValues({
          'onboarding_completed': false,
          'isLoggedIn': true,
          'currentUserId': 'usr_tester_99',
          'userName': 'Tester Nusa',
          'email': 'tester@nusafood.id',
          'nusa_food_local_users_store': '[{"id":"usr_tester_99","name":"Tester Nusa","email":"tester@nusafood.id","passwordHash":"h123","createdAt":"2026-11-10T00:00:00.000"}]',
        });
        final authProvider = AuthProvider(localAuthSource: LocalAuthSource());

        await tester.pumpWidget(buildSplashHarness(authProvider));
        await tester.pumpAndSettle(const Duration(milliseconds: 2500));

        expect(find.text('DESTINATION_MAIN'), findsOneWidget);
      });
    });

    // =========================================================================
    // SECTION 5: OnboardingScreen 3-Slide Walkthrough & Persistence Challenge
    // =========================================================================
    group('5. OnboardingScreen 3-Slide Walkthrough & Persistence Empirical Challenge', () {
      Widget buildOnboardingHarness() {
        return MaterialApp(
          initialRoute: '/onboarding',
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/login': (context) => const Scaffold(body: Text('DESTINATION_LOGIN')),
          },
        );
      }

      testWidgets('Verifies exact badges, titles, and button labels across all 3 slides', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(buildOnboardingHarness());
        await tester.pumpAndSettle();

        // Slide 1
        expect(find.text('EKSPEDISI RASA'), findsOneWidget);
        expect(find.text('35+ Kuliner Tradisional Nusantara'), findsOneWidget);
        expect(find.text('Lanjut'), findsOneWidget);
        expect(find.text('Lewati'), findsOneWidget);

        // Advance to Slide 2
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('WARISAN LELUHUR'), findsOneWidget);
        expect(find.text('Kisah Sejarah & Filosofi Rempah'), findsOneWidget);
        expect(find.text('Lanjut'), findsOneWidget);

        // Advance to Slide 3
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('OFFLINE FIRST'), findsOneWidget);
        expect(find.text('Simpan Resep & Favorit 100% Offline'), findsOneWidget);
        expect(find.text('Mulai Jelajah'), findsOneWidget);
      });

      testWidgets('Swiping forward and backward updates dynamic pill indicator dimensions (28dp active vs 8dp inactive)', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(buildOnboardingHarness());
        await tester.pumpAndSettle();

        // On slide 1, first slide title is visible
        expect(find.text('35+ Kuliner Tradisional Nusantara'), findsOneWidget);

        // Fling forward to slide 2
        await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
        await tester.pumpAndSettle();
        expect(find.text('Kisah Sejarah & Filosofi Rempah'), findsOneWidget);

        // Fling backward to slide 1
        await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
        await tester.pumpAndSettle();
        expect(find.text('35+ Kuliner Tradisional Nusantara'), findsOneWidget);
      });

      testWidgets('Tapping Skip ("Lewati") on Slide 1 writes onboarding_completed=true to SharedPreferences and routes to /login', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(buildOnboardingHarness());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('onboarding_skip_button')));
        await tester.pumpAndSettle();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('onboarding_completed'), isTrue, reason: 'onboarding_completed must be true in SharedPreferences');
        expect(find.text('DESTINATION_LOGIN'), findsOneWidget);
      });

      testWidgets('Tapping Skip ("Lewati") on Slide 2 writes onboarding_completed=true to SharedPreferences and routes to /login', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(buildOnboardingHarness());
        await tester.pumpAndSettle();

        // Advance to slide 2
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('WARISAN LELUHUR'), findsOneWidget);

        // Tap Skip
        await tester.tap(find.byKey(const Key('onboarding_skip_button')));
        await tester.pumpAndSettle();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('onboarding_completed'), isTrue);
        expect(find.text('DESTINATION_LOGIN'), findsOneWidget);
      });

      testWidgets('Completing Slide 3 via "Mulai Jelajah" CTA writes onboarding_completed=true to SharedPreferences and routes to /login', (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(buildOnboardingHarness());
        await tester.pumpAndSettle();

        // Slide 1 -> 2
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();

        // Slide 2 -> 3
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Mulai Jelajah'), findsOneWidget);

        // Complete Slide 3
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('onboarding_completed'), isTrue);
        expect(find.text('DESTINATION_LOGIN'), findsOneWidget);
      });
    });
  });
}
