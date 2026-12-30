import 'package:example/swipe_deck_example.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('A favorite survives a round of taps, swipes and button clicks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SwipeDeckExample()));
    await tester.tap(find.byTooltip('Guardar en favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 4'), findsOneWidget);
    final Finder deck = find.byType(SwipeDeckWidget);
    await tester.tap(deck);
    await tester.pumpAndSettle();
    expect(find.text('2 de 4'), findsOneWidget);
    await tester.drag(deck, const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(find.text('3 de 4'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('4 de 4'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 4'), findsOneWidget);
    expect(find.byTooltip('Quitar de favoritos').hitTestable(), findsOneWidget);
  });
}
