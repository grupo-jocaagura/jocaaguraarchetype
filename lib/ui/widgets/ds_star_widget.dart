part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// A passive, left-to-right star with a circular fill edge.
///
/// ```dart
/// const DsStarWidget(fill: 0.5, semanticLabel: 'Half a star')
/// ```
///
/// Prefer the design system's semantic warning palette and theme colors.
/// Each explicit appearance parameter overrides only its own default.
/// Invalid numeric parameters throw [ArgumentError] during build.
class DsStarWidget extends StatelessWidget {
  const DsStarWidget({
    required this.fill,
    this.size = defaultSize,
    this.gradientCenter = defaultGradientCenter,
    this.gradientRadius = defaultGradientRadius,
    this.shadowAlpha = defaultShadowAlpha,
    this.fillGradient,
    this.outlineColor,
    this.highlightColor,
    this.shadowColor,
    this.semanticLabel,
    super.key,
  });

  /// Preferred side length in logical pixels.
  static const double defaultSize = 18;

  /// Light source of the theme's radial gradient.
  static const Alignment defaultGradientCenter = Alignment(-0.32, -0.53);

  /// Radius as a fraction of the star's side length.
  static const double defaultGradientRadius = 0.61;

  /// Opacity applied to the theme shadow color.
  static const double defaultShadowAlpha = 0.28;

  /// Horizontal progress from 0 (empty) to 1 (full), inclusive.
  /// The curved edge crosses the center at 0.5.
  final double fill;

  /// Preferred side length in logical pixels. Must be positive and finite.
  final double size;

  /// Finite center of the radial gradient when [fillGradient] is omitted.
  final Alignment gradientCenter;

  /// Positive, finite relative radius when [fillGradient] is omitted.
  final double gradientRadius;

  /// Opacity in [0, 1] applied only when [shadowColor] is omitted.
  final double shadowAlpha;

  /// Gradient anchored to the full star, independent of [fill].
  /// Overrides both [gradientCenter] and [gradientRadius].
  final Gradient? fillGradient;

  /// Color of the continuous outline, including when empty.
  final Color? outlineColor;

  /// Color of the reflection inside the filled region.
  final Color? highlightColor;

  /// Exterior shadow with its own opacity, overriding [shadowAlpha].
  final Color? shadowColor;

  /// A nonblank label exposes one informational image. Otherwise decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!fill.isFinite || fill < 0 || fill > 1) {
      throw ArgumentError.value(fill, 'fill', 'Must be finite and in [0, 1].');
    }
    if (!size.isFinite || size <= 0) {
      throw ArgumentError.value(size, 'size', 'Must be finite and positive.');
    }
    if (!gradientCenter.x.isFinite || !gradientCenter.y.isFinite) {
      throw ArgumentError.value(
        gradientCenter,
        'gradientCenter',
        'Coordinates must be finite.',
      );
    }
    if (!gradientRadius.isFinite || gradientRadius <= 0) {
      throw ArgumentError.value(
        gradientRadius,
        'gradientRadius',
        'Must be finite and positive.',
      );
    }
    if (!shadowAlpha.isFinite || shadowAlpha < 0 || shadowAlpha > 1) {
      throw ArgumentError.value(
        shadowAlpha,
        'shadowAlpha',
        'Must be finite and in [0, 1].',
      );
    }
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final ModelSemanticColors? semantic = theme
        .extension<DsSemanticColorsExtension>()
        ?.semantic;
    final bool dark = theme.brightness == Brightness.dark;
    final Color container =
        semantic?.warningContainer ?? scheme.tertiaryContainer;
    final Color accent = semantic?.warning ?? scheme.tertiary;
    final Widget star = CustomPaint(
      size: Size.square(size),
      painter: _DsStarPainter(
        fill: fill,
        gradient:
            fillGradient ??
            RadialGradient(
              center: gradientCenter,
              radius: gradientRadius,
              colors: dark
                  ? <Color>[accent, container]
                  : <Color>[container, accent],
            ),
        direction: Directionality.maybeOf(context) ?? TextDirection.ltr,
        outline: outlineColor ?? scheme.primary,
        highlight:
            highlightColor ?? (dark ? scheme.onSurface : scheme.onPrimary),
        shadow: shadowColor ?? scheme.shadow.withValues(alpha: shadowAlpha),
      ),
    );
    final String label = semanticLabel?.trim() ?? '';
    return label.isEmpty
        ? star
        : Semantics(image: true, label: label, child: star);
  }
}

class _DsStarPainter extends CustomPainter {
  const _DsStarPainter({
    required this.fill,
    required this.gradient,
    required this.direction,
    required this.outline,
    required this.highlight,
    required this.shadow,
  });

  final double fill;
  final Gradient gradient;
  final TextDirection direction;
  final Color outline;
  final Color highlight;
  final Color shadow;

  // Jugoso / Estrella (396:449), in the original 18 × 18 design space.
  static final Path _star = Path()
    ..moveTo(7.31, 2.77)
    ..cubicTo(8.155, 0.966, 9.845, 0.966, 10.69, 2.77)
    ..lineTo(11.56, 4.60)
    ..cubicTo(11.76, 5.02, 12.10, 5.24, 12.56, 5.30)
    ..lineTo(14.69, 5.59)
    ..cubicTo(16.72, 5.87, 17.17, 7.47, 15.67, 8.87)
    ..lineTo(14.19, 10.26)
    ..cubicTo(13.85, 10.57, 13.73, 10.96, 13.82, 11.45)
    ..lineTo(14.19, 13.46)
    ..cubicTo(14.56, 15.46, 13.20, 16.42, 11.40, 15.44)
    ..lineTo(9.60, 14.47)
    ..cubicTo(9.21, 14.26, 8.79, 14.26, 8.40, 14.47)
    ..lineTo(6.60, 15.44)
    ..cubicTo(4.80, 16.42, 3.44, 15.46, 3.81, 13.46)
    ..lineTo(4.18, 11.45)
    ..cubicTo(4.27, 10.96, 4.15, 10.57, 3.81, 10.26)
    ..lineTo(2.33, 8.87)
    ..cubicTo(0.83, 7.47, 1.28, 5.87, 3.31, 5.59)
    ..lineTo(5.44, 5.30)
    ..cubicTo(5.90, 5.24, 6.24, 5.02, 6.44, 4.60)
    ..close();

  static final Path _exterior = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(const Rect.fromLTWH(0, 0, 18, 18))
    ..addPath(_star, Offset.zero);

  static final Path _reflection = Path()
    ..moveTo(4.5, 7.3)
    ..lineTo(7.3, 6.9)
    ..lineTo(8.85, 3.72);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final double side = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 18);

    // Keep even the empty interior transparent.
    if (shadow.a > 0) {
      canvas.save();
      canvas.clipPath(_exterior);
      canvas.translate(0, 1.4);
      canvas.drawPath(
        _star,
        Paint()
          ..color = shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6),
      );
      canvas.restore();
    }

    if (fill > 0) {
      canvas.save();
      if (fill < 1) {
        // The leading edge moves between the inner tips (x ≈ 2 and 16).
        // A fixed radius keeps its curvature stable throughout the sweep.
        const double radius = 13.5;
        final double edge = 2 + 14 * fill;
        final Rect circle = Rect.fromCircle(
          center: Offset(edge - radius, 8.5),
          radius: radius,
        );
        canvas.clipPath(Path()..addOval(circle));
      }
      canvas.drawPath(
        _star,
        Paint()
          ..shader = gradient.createShader(
            const Rect.fromLTWH(0, 0, 18, 18),
            textDirection: direction,
          ),
      );
      canvas.drawPath(
        _reflection,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 0.94
          ..color = highlight,
      );
      canvas.restore();
    }

    canvas.drawPath(
      _star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.35
        ..color = outline,
    );
    canvas.restore();
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_DsStarPainter oldDelegate) =>
      fill != oldDelegate.fill ||
      gradient != oldDelegate.gradient ||
      direction != oldDelegate.direction ||
      outline != oldDelegate.outline ||
      highlight != oldDelegate.highlight ||
      shadow != oldDelegate.shadow;
}
