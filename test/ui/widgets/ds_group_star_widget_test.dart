import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    Directionality(
      textDirection: direction,
      child: Center(child: child),
    );

void main() {
  final Finder group = find.byType(DsGroupStarWidget);
  final Finder stars = find.byType(DsStarWidget);

  testWidgets(
    'distributes progress on rebuild without rounding the last fraction',
    (WidgetTester tester) async {
      for (final (double value, List<double> expected)
          in <(double, List<double>)>[
            (0.4, <double>[1, 1, 0, 0, 0]),
            (0.65, <double>[1, 1, 1, 0.25, 0]),
            (0.9, <double>[1, 1, 1, 1, 0.5]),
            (0.5, <double>[1, 0.5, 0]),
            (0.37, <double>[0.37]),
          ]) {
        await tester.pumpWidget(
          _host(
            DsGroupStarWidget(starCount: expected.length, completion: value),
          ),
        );
        expect(
          tester
              .widgetList<DsStarWidget>(stars)
              .map((DsStarWidget s) => s.fill),
          expected,
        );
      }
    },
  );

  testWidgets('saturates out-of-range values and treats NaN as empty', (
    WidgetTester tester,
  ) async {
    for (final double value in <double>[
      double.negativeInfinity,
      -0.2,
      0,
      double.nan,
      1,
      1.2,
      double.infinity,
    ]) {
      await tester.pumpWidget(
        _host(DsGroupStarWidget(starCount: 5, completion: value)),
      );
      expect(stars, findsNWidgets(5));
      for (final DsStarWidget star in tester.widgetList<DsStarWidget>(stars)) {
        expect(star.fill, value >= 1 ? 1 : 0);
      }
    }
  });

  testWidgets('keeps the Figma margins and physical fill order in RTL', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const DsGroupStarWidget(starCount: 5, completion: 0.9),
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.getSize(group), const Size(124, 36));
    final Offset origin = tester.getTopLeft(group);
    for (int i = 0; i < 5; i++) {
      expect(tester.getTopLeft(stars.at(i)) - origin, Offset(10 + 21.0 * i, 9));
      expect(tester.getSize(stars.at(i)), const Size.square(18));
      expect(tester.widget<DsStarWidget>(stars.at(i)).fill, i < 4 ? 1 : 0.5);
    }
  });

  testWidgets('scales the row uniformly and centers the entire padded frame', (
    WidgetTester tester,
  ) async {
    for (final (Size frame, double side, Offset first)
        in <(Size, double, Offset)>[
          (const Size(248, 72), 36, const Offset(20, 18)),
          (const Size(124, 72), 18, const Offset(10, 27)),
          (const Size(248, 36), 18, const Offset(72, 9)),
        ]) {
      await tester.pumpWidget(
        _host(DsGroupStarWidget(starCount: 5, completion: 1, size: frame)),
      );
      expect(tester.getSize(group), frame);
      expect(tester.getTopLeft(stars.first) - tester.getTopLeft(group), first);
      expect(tester.getSize(stars.last), Size.square(side));
      expect(tester.widget<DsStarWidget>(stars.last).size, side);
    }
  });

  testWidgets(
    'scales custom padding and gaps once, including asymmetric insets',
    (WidgetTester tester) async {
      for (final double scale in <double>[1, 2]) {
        final Size frame = const Size(114, 24) * scale;
        await tester.pumpWidget(
          _host(
            DsGroupStarWidget(
              starCount: 5,
              completion: 0.9,
              size: scale == 1 ? null : frame,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 3,
              ),
            ),
          ),
        );
        expect(tester.getSize(group), frame);
        expect(
          tester.getTopLeft(stars.first) - tester.getTopLeft(group),
          const Offset(6, 3) * scale,
        );
        expect(
          tester.getBottomRight(group) - tester.getBottomRight(stars.last),
          const Offset(6, 3) * scale,
        );
        expect(
          tester.getTopLeft(stars.at(1)) - tester.getTopRight(stars.first),
          const Offset(3, 0) * scale,
        );
      }
      await tester.pumpWidget(
        _host(
          const DsGroupStarWidget(
            starCount: 1,
            completion: 0.37,
            contentPadding: EdgeInsets.fromLTRB(1, 2, 3, 4),
            size: Size(44, 48),
          ),
        ),
      );
      expect(
        tester.getTopLeft(stars) - tester.getTopLeft(group),
        const Offset(2, 4),
      );
      expect(
        tester.getBottomRight(group) - tester.getBottomRight(stars),
        const Offset(6, 8),
      );
    },
  );

  testWidgets('respects parent constraints, zero padding and empty frames', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 30,
          child: DsGroupStarWidget(
            starCount: 3,
            completion: 0.5,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
    expect(tester.getSize(group), const Size(30, 18));
    expect(tester.getSize(stars.first), const Size.square(9));
    expect(
      tester.getTopLeft(stars.first) - tester.getTopLeft(group),
      const Offset(0, 4.5),
    );
    expect(tester.getTopRight(stars.last).dx, tester.getTopRight(group).dx);
    for (final Size size in <Size>[const Size(0, 36), const Size(124, 0)]) {
      await tester.pumpWidget(
        _host(DsGroupStarWidget(starCount: 5, completion: 1, size: size)),
      );
      expect(tester.getSize(group), size);
      expect(stars, findsNothing);
    }
  });

  testWidgets('rejects nonpositive counts and invalid dimensions or insets', (
    WidgetTester tester,
  ) async {
    for (final int count in <int>[0, -1]) {
      await tester.pumpWidget(
        _host(DsGroupStarWidget(starCount: count, completion: 1)),
      );
      expect(tester.takeException(), isArgumentError);
    }
    for (final double invalid in <double>[-1, double.nan, double.infinity]) {
      for (final Size size in <Size>[Size(invalid, 36), Size(124, invalid)]) {
        await tester.pumpWidget(
          _host(DsGroupStarWidget(starCount: 5, completion: 1, size: size)),
        );
        expect(tester.takeException(), isArgumentError);
      }
      await tester.pumpWidget(
        _host(
          DsGroupStarWidget(
            starCount: 5,
            completion: 1,
            contentPadding: EdgeInsets.only(bottom: invalid),
          ),
        ),
      );
      expect(tester.takeException(), isArgumentError);
    }
  });

  testWidgets('forwards one palette to every star', (
    WidgetTester tester,
  ) async {
    const Gradient gradient = LinearGradient(
      colors: <Color>[Colors.yellow, Colors.orange],
    );
    await tester.pumpWidget(
      _host(
        const DsGroupStarWidget(
          starCount: 3,
          completion: 0.5,
          fillGradient: gradient,
          outlineColor: Colors.blue,
          highlightColor: Colors.white,
          shadowColor: Colors.transparent,
        ),
      ),
    );
    for (final DsStarWidget star in tester.widgetList<DsStarWidget>(stars)) {
      expect(star.fillGradient, gradient);
      expect(star.outlineColor, Colors.blue);
      expect(star.highlightColor, Colors.white);
      expect(star.shadowColor, Colors.transparent);
    }
  });

  testWidgets('exposes one image or stays decorative and passes taps through', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    for (final String? label in <String?>[null, '  ', '  90 %  ']) {
      await tester.pumpWidget(
        _host(
          Stack(
            children: <Widget>[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 124, height: 36),
              ),
              DsGroupStarWidget(
                starCount: 5,
                completion: 0.9,
                semanticLabel: label,
              ),
            ],
          ),
        ),
      );
      if (label == null || label.trim().isEmpty) {
        expect(
          find.descendant(of: group, matching: find.byType(Semantics)),
          findsNothing,
        );
      } else {
        final Finder image = find.bySemanticsLabel('90 %');
        expect(image, findsOneWidget);
        final SemanticsNode node = tester.getSemantics(image);
        expect(node.flagsCollection.isImage, isTrue);
        expect(node.childrenCount, 0);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      }
      await tester.tapAt(tester.getCenter(stars.first));
    }
    expect(taps, 3);
  });
}
