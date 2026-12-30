import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(
  double value, {
  bool animate = true,
  bool reduced = false,
  int count = 5,
  double initial = DsGroupStarWidget.defaultInitialScale,
  double peak = DsGroupStarWidget.defaultPeakScale,
  Duration fill = DsGroupStarWidget.defaultFillDuration,
  Duration turn = DsGroupStarWidget.defaultCelebrationDuration,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: DsGroupStarWidget(
        starCount: count,
        completion: value,
        animate: animate,
        initialScale: initial,
        peakScale: peak,
        fillDuration: fill,
        celebrationDuration: turn,
        semanticLabel: 'Progress',
      ),
    ),
  ),
);

void main() {
  final Finder stars = find.byType(DsStarWidget);
  final Finder transforms = find.descendant(
    of: find.byType(DsGroupStarWidget),
    matching: find.byType(Transform),
  );
  List<double> fills(WidgetTester tester) => tester
      .widgetList<DsStarWidget>(stars)
      .map((DsStarWidget star) => star.fill)
      .toList();
  Matrix4 matrix(WidgetTester tester, int i) =>
      tester.widget<Transform>(transforms.at(i)).transform;
  double angle(WidgetTester tester, int i) {
    final Matrix4 m = matrix(tester, i);
    return math.atan2(m[1], m[0]);
  }

  double zoom(WidgetTester tester, int i) {
    final Matrix4 m = matrix(tester, i);
    return math.sqrt(m[0] * m[0] + m[1] * m[1]);
  }

  testWidgets(
    'partial star reaches peak and every star turns around its own center',
    (WidgetTester tester) async {
      await tester.pumpWidget(_host(0.65));
      expect(fills(tester), everyElement(0));
      final List<Offset> centers = <Offset>[
        for (int i = 0; i < 5; i++) tester.getCenter(stars.at(i)),
      ];
      for (int i = 0; i < 5; i++) {
        expect(zoom(tester, i), 0.5);
      }
      await tester.pump(const Duration(milliseconds: 450));
      expect(fills(tester)[0], 1);
      expect(fills(tester)[1], closeTo(0.625, 0.01));
      expect(zoom(tester, 0), closeTo(1.2, 0.001));
      expect(zoom(tester, 1), inExclusiveRange(0.5, 1.2));
      expect(zoom(tester, 2), 0.5);
      await tester.pump(const Duration(milliseconds: 450));
      expect(fills(tester), <double>[1, 1, 1, 0.25, 0]);
      for (int i = 0; i < 5; i++) {
        expect(zoom(tester, i), closeTo(i == 4 ? 0.5 : 1.2, 0.001));
        expect(angle(tester, i), closeTo(0, 0.001));
      }
      await tester.pump(const Duration(milliseconds: 40));
      expect(angle(tester, 0), lessThan(0));
      await tester.pump(const Duration(milliseconds: 160));
      final double rotation = angle(tester, 0);
      expect(rotation.abs(), greaterThan(0.5));
      for (int i = 0; i < 5; i++) {
        expect(angle(tester, i), closeTo(rotation, 0.001));
        expect(
          tester.getCenter(stars.at(i)),
          offsetMoreOrLessEquals(centers[i]),
        );
      }
      expect(zoom(tester, 4), inExclusiveRange(0.5, 1.0));
      expect(find.bySemanticsLabel('Progress'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 250));
      expect(transforms, findsNothing);
      expect(fills(tester), <double>[1, 1, 1, 0.25, 0]);
      expect(
        tester.getSize(find.byType(DsGroupStarWidget)),
        const Size(124, 36),
      );
    },
  );

  testWidgets(
    'updates from rest, ignores equivalent targets and drains without spinning',
    (WidgetTester tester) async {
      await tester.pumpWidget(_host(0));
      expect(transforms, findsNothing);
      await tester.pumpWidget(_host(0.4));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_host(1));
      expect(fills(tester), <double>[1, 1, 0, 0, 0]);
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpWidget(_host(1.2));
      await tester.pump(const Duration(milliseconds: 450));
      expect(fills(tester), everyElement(1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(angle(tester, 0).abs(), greaterThan(0.5));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_host(0.4));
      await tester.pump(const Duration(milliseconds: 450));
      expect(fills(tester)[3], closeTo(0.5, 0.01));
      expect(angle(tester, 0), 0);
      expect(zoom(tester, 0), 1);
      await tester.pump(const Duration(milliseconds: 450));
      expect(transforms, findsNothing);
      expect(fills(tester), <double>[1, 1, 0, 0, 0]);
    },
  );

  testWidgets('retargeting during fill and spin preserves the visible frame', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(0.7));
    await tester.pump(const Duration(milliseconds: 400));
    final List<double> before = fills(tester);
    final double size = zoom(tester, 1);
    await tester.pumpWidget(_host(0.9));
    expect(fills(tester), before);
    expect(zoom(tester, 1), size);
    await tester.pump(const Duration(milliseconds: 1100));
    final double turning = angle(tester, 1);
    await tester.pumpWidget(_host(0.2));
    expect(angle(tester, 1), closeTo(turning, 0.001));
    await tester.pumpAndSettle();
    expect(fills(tester), <double>[1, 0, 0, 0, 0]);
    await tester.pumpWidget(_host(1, count: 3));
    expect(stars, findsNWidgets(3));
    expect(fills(tester), everyElement(0));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'opt-out and reduced motion immediately settle and dispose the ticker',
    (WidgetTester tester) async {
      await tester.pumpWidget(_host(0.9, animate: false));
      expect(transforms, findsNothing);
      await tester.pumpWidget(_host(0.9));
      expect(fills(tester), everyElement(0));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpWidget(_host(0.9, reduced: true));
      expect(transforms, findsNothing);
      expect(fills(tester), <double>[1, 1, 1, 1, 0.5]);
      await tester.pumpWidget(_host(0.6, reduced: true));
      expect(fills(tester), <double>[1, 1, 1, 0, 0]);
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets('custom scale and duration settings allow skipping phases', (
    WidgetTester tester,
  ) async {
    const Duration short = Duration(milliseconds: 120);
    await tester.pumpWidget(
      _host(0.9, initial: 0.7, peak: 1.1, fill: short, turn: short),
    );
    expect(zoom(tester, 0), 0.7);
    await tester.pump(short);
    expect(zoom(tester, 4), closeTo(1.1, 0.001));
    await tester.pump(short);
    expect(transforms, findsNothing);
    await tester.pumpWidget(_host(1, fill: Duration.zero, turn: short));
    expect(fills(tester), everyElement(1));
    await tester.pump(short);
    expect(transforms, findsNothing);
    await tester.pumpWidget(_host(0, fill: Duration.zero, turn: Duration.zero));
    expect(fills(tester), everyElement(0));
    expect(transforms, findsNothing);
  });

  testWidgets('invalid animation parameters fail during build', (
    WidgetTester tester,
  ) async {
    for (final Widget bad in <Widget>[
      _host(1, initial: 0),
      _host(1, initial: 1.1),
      _host(1, initial: double.nan),
      _host(1, peak: 0.8),
      _host(1, peak: double.infinity),
      _host(1, fill: const Duration(seconds: -1)),
      _host(1, turn: const Duration(seconds: -1)),
    ]) {
      await tester.pumpWidget(bad);
      expect(tester.takeException(), isArgumentError);
    }
  });
}
