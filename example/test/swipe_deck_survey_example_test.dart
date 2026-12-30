import 'package:example/swipe_deck_survey_example.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget survey() => MaterialApp(
    theme: defaultModelDesignSystem().toThemeData(brightness: Brightness.light),
    home: const SwipeDeckSurveyExample(),
  );

  testWidgets(
    'Mixed gestures and DS buttons count once, including the final answer',
    (WidgetTester tester) async {
      await tester.pumpWidget(survey());
      final Finder deck = find.byType(DsSwipeDeckWidget);
      expect(find.byType(DsPrimaryButtonWidget), findsNWidgets(3));
      await tester.drag(deck, const Offset(45, 0));
      await tester.pumpAndSettle();
      expect(find.text('1 de 10'), findsOneWidget);
      await tester.drag(deck, const Offset(-170, 0));
      await tester.pumpAndSettle();
      await tester.drag(deck, const Offset(170, 0));
      await tester.pumpAndSettle();
      await tester.tap(deck);
      await tester.pumpAndSettle();
      expect(find.text('4 de 10'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('No'));
      await tester.tap(find.bySemanticsLabel('Sí'));
      await tester.pumpAndSettle();
      expect(find.text('5 de 10'), findsOneWidget);
      for (final String label in <String>['No sé', 'Sí', 'Sí', 'Sí', 'Sí']) {
        await tester.tap(find.bySemanticsLabel(label));
        await tester.pumpAndSettle();
      }
      expect(find.text('10 de 10'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('No'));
      await tester.pumpAndSettle();
      expect(deck, findsNothing);
      expect(find.text('Encuesta completada'), findsOneWidget);
      expect(find.text('5 de 10 · 50 %'), findsOneWidget);
      expect(find.text('3 de 10 · 30 %'), findsOneWidget);
      expect(find.text('2 de 10 · 20 %'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Repetir encuesta'));
      await tester.pumpAndSettle();
      expect(find.text('1 de 10'), findsOneWidget);
      expect(
        find.text('¿Te gusta el café sin azúcar?').hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets('The survey fits a narrow screen and accepts ten taps', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(survey());
    for (int i = 0; i < 10; i++) {
      await tester.tap(find.byType(DsSwipeDeckWidget));
      await tester.pumpAndSettle();
    }
    expect(find.text('10 de 10 · 100 %'), findsOneWidget);
    expect(find.text('0 de 10 · 0 %'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
