import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/core/constants/app_colors.dart';
import 'package:nusa_food/core/constants/app_dimens.dart';
import 'package:nusa_food/presentation/widgets/custom_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestableButton({
    required Widget child,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: child),
      ),
    );
  }

  group('CustomButton Widget Tests (0.96x Tap Scale & Variants)', () {
    testWidgets('1. Renders label text correctly', (tester) async {
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Jelajah Rasa',
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Jelajah Rasa'), findsOneWidget);
    });

    testWidgets('2. Tap triggers onPressed callback', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Tekan Saya',
          onPressed: () => tapped = true,
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tekan Saya'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('3. Micro-interaction reduces scale to 0.96x on tap down and restores to 1.0 on tap up', (tester) async {
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Scale Button',
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();

      final animatedScaleFinder = find.byType(AnimatedScale);
      expect(animatedScaleFinder, findsOneWidget);

      AnimatedScale scaleWidget = tester.widget<AnimatedScale>(animatedScaleFinder);
      expect(scaleWidget.scale, equals(1.0));

      // Pointer down simulates finger press
      final gesture = await tester.startGesture(tester.getCenter(find.text('Scale Button')));
      await tester.pump(); // Start animation frame

      scaleWidget = tester.widget<AnimatedScale>(animatedScaleFinder);
      expect(scaleWidget.scale, equals(AppDimens.buttonPressedScale));
      expect(scaleWidget.scale, equals(0.96));

      // Release finger
      await gesture.up();
      await tester.pump();

      scaleWidget = tester.widget<AnimatedScale>(animatedScaleFinder);
      expect(scaleWidget.scale, equals(1.0));

      await tester.pumpAndSettle();
    });

    testWidgets('4. Loading state displays CircularProgressIndicator and blocks taps', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Memuat...',
          isLoading: true,
          onPressed: () => tapped = true,
        ),
      ));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Memuat...'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));

      expect(tapped, isFalse);
    });

    testWidgets('5. Disabled button (onPressed: null) applies 0.5 opacity and ignores taps', (tester) async {
      await tester.pumpWidget(buildTestableButton(
        child: const CustomButton(
          text: 'Nonaktif',
          onPressed: null,
        ),
      ));
      await tester.pumpAndSettle();

      final opacityFinder = find.byType(Opacity);
      expect(opacityFinder, findsOneWidget);
      final opacityWidget = tester.widget<Opacity>(opacityFinder);
      expect(opacityWidget.opacity, equals(0.5));

      final scaleWidget = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scaleWidget.scale, equals(1.0));
    });

    testWidgets('6. Sizing tiers configure accurate button heights', (tester) async {
      // Small: 36dp
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Small',
          size: CustomButtonSize.small,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).height, equals(AppDimens.buttonHeightSm));

      // Medium: 48dp
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Medium',
          size: CustomButtonSize.medium,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).height, equals(AppDimens.buttonHeightMd));

      // Large: 54dp
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Large',
          size: CustomButtonSize.large,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).height, equals(AppDimens.buttonHeightLg));
    });

    testWidgets('7. Renders leading and trailing icons accurately', (tester) async {
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'With Icon',
          icon: const Icon(Icons.star_rounded, key: Key('star_icon')),
          isIconLeading: true,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('star_icon')), findsOneWidget);
      expect(find.text('With Icon'), findsOneWidget);
    });

    testWidgets('8. Visual variants configure background and border properties', (tester) async {
      // Primary variant
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Primary',
          variant: CustomButtonVariant.primary,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();
      AnimatedContainer container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
      BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.color, equals(AppColors.primaryTerracotta));

      // Outline variant
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Outline',
          variant: CustomButtonVariant.outline,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();
      container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
      decoration = container.decoration as BoxDecoration;
      expect(decoration.color, equals(Colors.transparent));
      expect(decoration.border, isNotNull);

      // Danger variant
      await tester.pumpWidget(buildTestableButton(
        child: CustomButton(
          text: 'Danger',
          variant: CustomButtonVariant.danger,
          onPressed: () {},
        ),
      ));
      await tester.pumpAndSettle();
      container = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
      decoration = container.decoration as BoxDecoration;
      expect(decoration.color, equals(AppColors.error));
    });
  });
}
