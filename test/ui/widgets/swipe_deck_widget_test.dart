import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const List<Widget> items = <Widget>[Text('A'), Text('B'), Text('C')];
  final Finder deck = find.byType(SwipeDeckWidget);

  Widget host({
    List<Widget> children = items,
    SwipeDeckController? controller,
    ValueChanged<int>? onChanged,
    int previewCount = 3,
  }) {
    return MaterialApp(
      home: Material(
        child: Center(
          child: SizedBox(
            width: 336,
            height: 396,
            child: SwipeDeckWidget(
              controller: controller,
              onChanged: onChanged,
              previewCount: previewCount,
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('Click slides, fades and advances once after the dissolve', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    final SwipeDeckController controller = SwipeDeckController();
    await tester.pumpWidget(
      host(controller: controller, onChanged: changes.add),
    );
    final Offset center = tester.getCenter(deck);
    final Finder opacity = find
        .ancestor(of: find.text('A'), matching: find.byType(Opacity))
        .first;
    await tester.tap(deck, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(tester.getCenter(find.text('A')).dx, closeTo(center.dx + 300, 0.1));
    expect(tester.widget<Opacity>(opacity).opacity, closeTo(0.56, 0.01));
    expect((tester.getCenter(find.text('B')) - center).distance, lessThan(0.1));
    controller.next();
    await tester.tap(deck);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<Opacity>(opacity).opacity, inExclusiveRange(0, 0.56));
    expect(changes, isEmpty);
    await tester.pumpAndSettle();
    expect(changes, <int>[1]);
    expect(find.text('B').hitTestable(), findsOneWidget);
    expect(find.text('A').hitTestable(), findsNothing);
  });

  for (final double sign in <double>[-1, 1]) {
    testWidgets('Tracks horizontal movement and exits toward $sign', (
      WidgetTester tester,
    ) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(host(onChanged: changes.add));
      final Offset center = tester.getCenter(deck);
      final TestGesture drag = await tester.startGesture(center);
      await drag.moveBy(Offset(25 * sign, 0));
      await drag.moveBy(Offset(110 * sign, 0));
      await tester.pump();
      expect(
        (tester.getCenter(find.text('A')).dx - center.dx) * sign,
        greaterThan(100),
      );
      await drag.up();
      await tester.pumpAndSettle();
      expect(changes, <int>[1]);
    });
  }

  testWidgets('A fast short fling advances but vertical scrolling does not', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          children: <Widget>[
            SizedBox(
              height: 300,
              child: SwipeDeckWidget(onChanged: changes.add, children: items),
            ),
            const SizedBox(height: 800),
          ],
        ),
      ),
    );
    await tester.drag(deck, const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(deck).dy, lessThan(0));
    expect(changes, isEmpty);
    await tester.fling(deck, const Offset(90, 0), 1100);
    await tester.pumpAndSettle();
    expect(changes, <int>[1]);
  });

  testWidgets('Short pulls and cancelled gestures return to the same item', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    await tester.pumpWidget(host(onChanged: changes.add));
    final Offset center = tester.getCenter(deck);
    await tester.drag(deck, const Offset(55, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('A')), center);
    final TestGesture drag = await tester.startGesture(center);
    await drag.moveBy(const Offset(25, 0));
    await drag.moveBy(const Offset(-140, 0));
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('A')), center);
    expect(changes, isEmpty);
  });

  testWidgets('Internal controls own their taps and previews stay inert', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    final List<int> taps = <int>[];
    await tester.pumpWidget(
      host(
        onChanged: changes.add,
        children: <Widget>[
          for (int i = 0; i < 2; i++)
            Center(
              child: TextButton(
                onPressed: () => taps.add(i),
                child: Text('$i'),
              ),
            ),
        ],
      ),
    );
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    expect(taps, <int>[0]);
    expect(changes, isEmpty);
    await tester.tapAt(tester.getTopLeft(deck) + const Offset(40, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(taps, <int>[0, 1]);
    expect(changes, <int>[1]);
  });

  testWidgets('Controller follows attachment and wraps to the first index', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    final SwipeDeckController first = SwipeDeckController();
    final SwipeDeckController second = SwipeDeckController();
    await tester.pumpWidget(host(controller: first, onChanged: changes.add));
    first.next();
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(controller: second, onChanged: changes.add));
    first.next();
    await tester.pumpAndSettle();
    expect(changes, <int>[1]);
    second.next();
    await tester.pumpAndSettle();
    second.next();
    await tester.pumpAndSettle();
    expect(changes, <int>[1, 2, 0]);
    second.next();
    await tester.pumpWidget(const SizedBox.shrink());
    second.next();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shrinking the list mid-flight cancels obsolete changes', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    final SwipeDeckController controller = SwipeDeckController();
    await tester.pumpWidget(
      host(controller: controller, onChanged: changes.add),
    );
    await tester.tap(deck);
    await tester.pumpAndSettle();
    controller.next();
    await tester.pump();
    await tester.pumpWidget(
      host(
        children: const <Widget>[Text('Only')],
        controller: controller,
        onChanged: changes.add,
      ),
    );
    await tester.tap(deck);
    controller.next();
    await tester.pumpAndSettle();
    expect(find.text('Only'), findsOneWidget);
    await tester.pumpWidget(
      host(
        children: const <Widget>[],
        controller: controller,
        onChanged: changes.add,
      ),
    );
    controller.next();
    await tester.pumpAndSettle();
    expect(find.text('Only'), findsNothing);
    expect(changes, <int>[1]);
  });

  testWidgets(
    'Only mounts the visible items and preserves the promoted child',
    (WidgetTester tester) async {
      final List<Widget> children = List<Widget>.generate(
        6,
        (int i) => Text('$i'),
      );
      await tester.pumpWidget(host(children: children));
      expect(find.text('4'), findsNothing);
      final Element second = tester.element(find.text('1'));
      await tester.tap(deck);
      await tester.pumpAndSettle();
      expect(tester.element(find.text('1')), same(second));
      expect(find.text('4'), findsOneWidget);
      await tester.pumpWidget(host(children: children, previewCount: 0));
      expect(find.text('2'), findsNothing);
      await tester.tap(deck);
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsNothing);
    },
  );
}
