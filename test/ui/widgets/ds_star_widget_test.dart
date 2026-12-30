import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

const Key _boundary = Key('star');

Widget _host(Widget child, {ThemeData? theme}) => Theme(
  data: theme ?? ThemeData(),
  child: Directionality(
    textDirection: TextDirection.rtl,
    child: Center(
      child: RepaintBoundary(key: _boundary, child: child),
    ),
  ),
);

// Sample the actual painted widget in 18 × 18 design coordinates.
Future<Color Function(double, double)> _pixels(WidgetTester tester) async {
  final RenderRepaintBoundary boundary = tester.renderObject(
    find.byKey(_boundary),
  );
  final ui.Image image = boundary.toImageSync(
    pixelRatio: 180 / boundary.size.width,
  );
  final int width = image.width;
  final ByteData? bytes = await tester.runAsync<ByteData?>(
    () => image.toByteData(),
  );
  image.dispose();
  return (double x, double y) {
    final int offset = 4 * ((y * 10).floor() * width + (x * 10).floor());
    return Color.fromARGB(
      bytes!.getUint8(offset + 3),
      bytes.getUint8(offset),
      bytes.getUint8(offset + 1),
      bytes.getUint8(offset + 2),
    );
  };
}

void main() {
  testWidgets('the circular mask clips only fill and reflection, even in RTL', (
    WidgetTester tester,
  ) async {
    const Color ink = Color(0xFF0044BB);
    const Color gold = Color(0xFFFFBB00);
    const Color shine = Color(0xFFFFFFDD);
    for (final double fill in <double>[0, 0.25, 0.5, 0.75, 1]) {
      await tester.pumpWidget(
        _host(
          DsStarWidget(
            fill: fill,
            fillGradient: const LinearGradient(colors: <Color>[gold, gold]),
            highlightColor: shine,
            outlineColor: ink,
          ),
        ),
      );
      final Color Function(double, double) pixel = await _pixels(tester);
      expect(tester.getSize(find.byType(DsStarWidget)), const Size.square(18));
      expect(pixel(9, 1.4), ink);
      expect(pixel(16.4, 7), ink);
      expect(pixel(5, 16.9).a, greaterThan(0));
      expect(pixel(4, 8), fill > 0 ? gold : Colors.transparent);
      expect(pixel(6, 7.1), fill >= 0.5 ? shine : Colors.transparent);
      expect(pixel(10, 8), fill >= 0.75 ? gold : Colors.transparent);
      expect(pixel(14, 8), fill == 1 ? gold : Colors.transparent);
      if (fill == 0.5) {
        // A rectangular clip would also color the lower sample.
        expect(pixel(8.8, 8.5), gold);
        expect(pixel(8.8, 12.5), Colors.transparent);
      }
    }
  });

  testWidgets(
    'a changing fraction reveals the same gradient without rescaling it',
    (WidgetTester tester) async {
      await tester.pumpWidget(_host(const DsStarWidget(fill: 0.4)));
      final Color Function(double, double) partial = await _pixels(tester);
      await tester.pumpWidget(_host(const DsStarWidget(fill: 1)));
      final Color Function(double, double) full = await _pixels(tester);
      expect(partial(5, 8), full(5, 8));
      expect(partial(11, 8), Colors.transparent);
      expect(full(11, 8).a, 1);
    },
  );

  testWidgets('theme and explicit appearance changes repaint the same star', (
    WidgetTester tester,
  ) async {
    final ThemeData light = defaultModelDesignSystem().toThemeData(
      brightness: Brightness.light,
    );
    final ThemeData dark = defaultModelDesignSystem().toThemeData(
      brightness: Brightness.dark,
    );
    const DsStarWidget star = DsStarWidget(fill: 1, size: 54);
    for (final ThemeData theme in <ThemeData>[light, dark]) {
      await tester.pumpWidget(_host(star, theme: theme));
      expect(tester.getSize(find.byType(DsStarWidget)), const Size.square(54));
      final Color Function(double, double) pixel = await _pixels(tester);
      expect(pixel(9, 1.4).toARGB32(), theme.colorScheme.primary.toARGB32());
      final Color highlight = theme.brightness == Brightness.dark
          ? theme.colorScheme.onSurface
          : theme.colorScheme.onPrimary;
      expect(pixel(6, 7.1).toARGB32(), highlight.toARGB32());
      expect(pixel(9, 8), isNot(pixel(12, 13)));
    }
    await tester.pumpWidget(
      _host(
        const DsStarWidget(fill: 1, size: 54, shadowColor: Colors.transparent),
        theme: dark,
      ),
    );
    final Color Function(double, double) noShadow = await _pixels(tester);
    expect(noShadow(5, 16.9), Colors.transparent);
    await tester.pumpWidget(
      _host(
        const DsStarWidget(fill: 1, size: 36, outlineColor: Colors.green),
        theme: dark,
      ),
    );
    expect(tester.getSize(find.byType(DsStarWidget)), const Size.square(36));
    final Color Function(double, double) resized = await _pixels(tester);
    expect(resized(9, 1.4).toARGB32(), Colors.green.toARGB32());
  });

  testWidgets('rejects invalid fill and size values during build', (
    WidgetTester tester,
  ) async {
    for (final double fill in <double>[
      -0.01,
      1.01,
      double.nan,
      double.infinity,
    ]) {
      await tester.pumpWidget(_host(DsStarWidget(fill: fill)));
      expect(tester.takeException(), isArgumentError);
    }
    for (final double size in <double>[0, -1, double.nan, double.infinity]) {
      await tester.pumpWidget(_host(DsStarWidget(fill: 1, size: size)));
      expect(tester.takeException(), isArgumentError);
    }
  });

  testWidgets('decorative by default or one labeled image without actions', (
    WidgetTester tester,
  ) async {
    for (final String? label in <String?>[null, '  ']) {
      await tester.pumpWidget(
        _host(DsStarWidget(fill: 1, semanticLabel: label)),
      );
      expect(
        find.descendant(
          of: find.byType(DsStarWidget),
          matching: find.byType(Semantics),
        ),
        findsNothing,
      );
    }
    await tester.pumpWidget(
      _host(const DsStarWidget(fill: 0.5, semanticLabel: '  Media estrella  ')),
    );
    final Finder labeled = find.bySemanticsLabel('Media estrella');
    expect(labeled, findsOneWidget);
    final SemanticsNode node = tester.getSemantics(labeled);
    expect(node.flagsCollection.isImage, isTrue);
    expect(node.getSemanticsData().hasAction(ui.SemanticsAction.tap), isFalse);
    expect(node.childrenCount, 0);
  });

  testWidgets('lets pointer events pass through to a control behind it', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      _host(
        Stack(
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.square(dimension: 18),
            ),
            const DsStarWidget(fill: 1),
          ],
        ),
      ),
    );
    await tester.tapAt(tester.getCenter(find.byType(DsStarWidget)));
    expect(taps, 1);
  });
}
