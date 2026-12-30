import 'package:example/swipe_deck_example.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('A favorite survives a round of taps, swipes and button clicks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SwipeDeckExample()));
    expect(find.byType(DsPrimaryButtonWidget), findsOneWidget);
    expect(find.byType(DsIconButtonWidget), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Guardar en favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 4'), findsOneWidget);
    final Finder deck = find.byType(DsSwipeDeckWidget);
    await tester.tap(deck);
    await tester.pumpAndSettle();
    expect(find.text('2 de 4'), findsOneWidget);
    expect(find.text('Tocaste la ficha'), findsOneWidget);
    await tester.drag(deck, const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(find.text('3 de 4'), findsOneWidget);
    expect(find.text('Deslizaste hacia la izquierda'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('4 de 4'), findsOneWidget);
    expect(find.text('Avance desde el control externo'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 4'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Quitar de favoritos').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('The page indicator can select a nonadjacent card', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: defaultModelDesignSystem().toThemeData(
          brightness: Brightness.light,
        ),
        home: const SwipeDeckExample(),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Ficha 4 de 4'));
    await tester.pumpAndSettle();
    expect(find.text('4 de 4'), findsOneWidget);
    expect(find.text('Horario de hoy').hitTestable(), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ficha 2 de 4'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 4'), findsOneWidget);
    await tester.drag(find.byType(DsSwipeDeckWidget), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(find.text('3 de 4'), findsOneWidget);
    expect(find.text('Deslizaste hacia la derecha'), findsOneWidget);
  });
}
