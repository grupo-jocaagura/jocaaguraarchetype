import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const List<Widget> items = <Widget>[Text('A'), Text('B'), Text('C')];
  final Finder deck = find.byType(DsSwipeDeckWidget);

  Widget host({
    List<Widget> children = items,
    DsSwipeDeckController? controller,
    ValueChanged<int>? onChanged,
    ValueChanged<DsSwipeDeckEvent>? onAction,
    bool loop = true,
    VoidCallback? onCompleted,
    int previewCount = 3,
  }) {
    return MaterialApp(
      home: Material(
        child: Center(
          child: SizedBox(
            width: 336,
            height: 396,
            child: DsSwipeDeckWidget(
              controller: controller,
              onChanged: onChanged,
              onAction: onAction,
              loop: loop,
              onCompleted: onCompleted,
              previewCount: previewCount,
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Finite decks accept the last action before completing exactly once',
    (WidgetTester tester) async {
      final DsSwipeDeckController controller = DsSwipeDeckController();
      final List<String> calls = <String>[];
      await tester.pumpWidget(
        host(
          controller: controller,
          loop: false,
          onChanged: (int i) => calls.add('index $i'),
          onAction: (DsSwipeDeckEvent event) {
            calls.add(
              '${event.action.name} ${event.previousIndex} ${event.currentIndex} ${event.isCompleted}',
            );
          },
          onCompleted: () => calls.add('complete'),
        ),
      );
      controller.swipeLeft();
      controller.swipeRight();
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      controller.swipeRight();
      await tester.pumpAndSettle();
      expect(find.text('B'), findsNothing);
      expect(find.text('C'), findsOneWidget);
      await tester.drag(deck, const Offset(40, 0));
      await tester.pumpAndSettle();
      controller.tap();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));
      expect(find.text('A'), findsNothing);
      expect(calls, hasLength(4));
      await tester.pumpAndSettle();
      expect(find.text('C'), findsNothing);
      controller.next();
      controller.animateTo(0);
      await tester.pumpAndSettle();
      expect(calls, <String>[
        'index 1',
        'swipeLeft 0 1 false',
        'index 2',
        'swipeRight 1 2 false',
        'tap 2 2 true',
        'complete',
      ]);
    },
  );

  testWidgets(
    'Empty finite decks are inert and one card can finish by gesture',
    (WidgetTester tester) async {
      final DsSwipeDeckController controller = DsSwipeDeckController();
      final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
      int completed = 0;
      Widget finite(List<Widget> children) => host(
        controller: controller,
        loop: false,
        children: children,
        onCompleted: () => completed++,
        onAction: events.add,
      );
      await tester.pumpWidget(finite(const <Widget>[]));
      controller.next();
      await tester.pumpAndSettle();
      expect(completed, 0);
      await tester.pumpWidget(finite(const <Widget>[Text('Only')]));
      await tester.drag(deck, const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(events.single.action, DsSwipeDeckAction.swipeRight);
      expect(events.single.isCompleted, isTrue);
      expect(completed, 1);
      await tester.pumpWidget(finite(const <Widget>[Text('Only')]));
      expect(find.text('Only'), findsNothing);
    },
  );

  testWidgets('Jumping to the last card does not answer it or wrap previews', (
    WidgetTester tester,
  ) async {
    final DsSwipeDeckController controller = DsSwipeDeckController();
    final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
    await tester.pumpWidget(
      host(controller: controller, loop: false, onAction: events.add),
    );
    controller.animateTo(2);
    await tester.pumpAndSettle();
    expect(events.single.isCompleted, isFalse);
    expect(find.text('A'), findsNothing);
    expect(find.text('B'), findsNothing);
    controller.next();
    await tester.pumpAndSettle();
    expect(events.last.action, DsSwipeDeckAction.programmatic);
    expect(events.last.isCompleted, isTrue);
  });

  testWidgets('Controller gestures keep the default loop and never complete', (
    WidgetTester tester,
  ) async {
    final DsSwipeDeckController controller = DsSwipeDeckController();
    final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
    await tester.pumpWidget(
      host(
        controller: controller,
        onAction: events.add,
        onCompleted: () => fail('The default deck must not complete'),
      ),
    );
    controller.swipeLeft();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      tester.getCenter(find.text('A')).dx,
      lessThan(tester.getCenter(deck).dx),
    );
    await tester.pumpAndSettle();
    controller.tap();
    await tester.pumpAndSettle();
    controller.swipeRight();
    await tester.pumpAndSettle();
    expect(events.last.currentIndex, 0);
    expect(events.every((DsSwipeDeckEvent e) => !e.isCompleted), isTrue);
  });

  testWidgets(
    'DS motion scales the transition and only the front is announced',
    (WidgetTester tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const <ThemeExtension<dynamic>>[
              DsExtendedTokensExtension(
                tokens: ModelDsExtendedTokens(
                  animationDuration: Duration(milliseconds: 600),
                ),
              ),
            ],
          ),
          home: DsSwipeDeckWidget(onChanged: changes.add, children: items),
        ),
      );
      expect(find.bySemanticsLabel('A'), findsOneWidget);
      expect(find.bySemanticsLabel('B'), findsNothing);
      await tester.tap(deck);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(changes, isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      expect(changes, <int>[1]);
      expect(find.bySemanticsLabel('B'), findsOneWidget);
      expect(find.bySemanticsLabel('A'), findsNothing);
    },
  );

  testWidgets('Only completed transitions report the action and both indices', (
    WidgetTester tester,
  ) async {
    final DsSwipeDeckController controller = DsSwipeDeckController();
    final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
    final List<int> changes = <int>[];
    await tester.pumpWidget(
      host(
        controller: controller,
        onChanged: changes.add,
        onAction: events.add,
      ),
    );
    await tester.tap(deck, kind: PointerDeviceKind.mouse);
    controller.next();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(events, isEmpty);
    await tester.pumpAndSettle();
    await tester.drag(deck, const Offset(-130, 0));
    await tester.pumpAndSettle();
    await tester.drag(deck, const Offset(130, 0));
    await tester.pumpAndSettle();
    controller.next();
    await tester.pumpAndSettle();
    expect(changes, <int>[1, 2, 0, 1]);
    expect(events.map((DsSwipeDeckEvent e) => e.currentIndex), changes);
    expect(events.map((DsSwipeDeckEvent e) => e.previousIndex), <int>[
      0,
      1,
      2,
      0,
    ]);
    expect(events.map((DsSwipeDeckEvent e) => e.action), <DsSwipeDeckAction>[
      DsSwipeDeckAction.tap,
      DsSwipeDeckAction.swipeLeft,
      DsSwipeDeckAction.swipeRight,
      DsSwipeDeckAction.programmatic,
    ]);
  });

  testWidgets(
    'Direct selection skips intermediate items and ignores invalid requests',
    (WidgetTester tester) async {
      final DsSwipeDeckController controller = DsSwipeDeckController();
      final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
      await tester.pumpWidget(
        host(controller: controller, onAction: events.add),
      );
      controller.animateTo(0);
      controller.animateTo(-1);
      controller.animateTo(3);
      controller.animateTo(2);
      controller.animateTo(1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.getCenter(find.text('C')), tester.getCenter(deck));
      expect(events, isEmpty);
      await tester.pumpAndSettle();
      expect(events.single.previousIndex, 0);
      expect(events.single.currentIndex, 2);
      expect(events.single.action, DsSwipeDeckAction.programmatic);
      expect(find.text('C').hitTestable(), findsOneWidget);
      controller.next();
      await tester.pumpAndSettle();
      expect(events.last.currentIndex, 0);
    },
  );

  testWidgets('Replacing the keyed destination cancels its pending event', (
    WidgetTester tester,
  ) async {
    final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
    await tester.pumpWidget(host(onAction: events.add));
    await tester.tap(deck);
    await tester.pump();
    await tester.pumpWidget(
      host(
        children: const <Widget>[
          Text('A'),
          Text('New', key: ValueKey<String>('new')),
          Text('C'),
        ],
        onAction: events.add,
      ),
    );
    await tester.pumpAndSettle();
    expect(events, isEmpty);
    expect(find.text('A').hitTestable(), findsOneWidget);
  });

  testWidgets('Click slides, fades and advances once after the dissolve', (
    WidgetTester tester,
  ) async {
    final List<int> changes = <int>[];
    final DsSwipeDeckController controller = DsSwipeDeckController();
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
              child: DsSwipeDeckWidget(onChanged: changes.add, children: items),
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
    final List<DsSwipeDeckEvent> events = <DsSwipeDeckEvent>[];
    await tester.pumpWidget(host(onChanged: changes.add, onAction: events.add));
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
    expect(events, isEmpty);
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
    final DsSwipeDeckController first = DsSwipeDeckController();
    final DsSwipeDeckController second = DsSwipeDeckController();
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
    final DsSwipeDeckController controller = DsSwipeDeckController();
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
