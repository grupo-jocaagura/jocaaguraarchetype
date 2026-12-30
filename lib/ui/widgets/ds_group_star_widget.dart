part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// A passive row of [DsStarWidget]s showing a fraction of a goal.
///
/// ```dart
/// const DsGroupStarWidget(
///   starCount: 5,
///   completion: 0.9,
///   semanticLabel: '90% complete',
/// )
/// ```
///
/// The example fills four stars and half of the fifth, starting at the left
/// even in RTL. Rebuild with a new [completion] to update the display.
/// Invalid counts, dimensions or padding throw [ArgumentError] during build.
class DsGroupStarWidget extends StatelessWidget {
  const DsGroupStarWidget({
    required this.starCount,
    required this.completion,
    this.size,
    this.contentPadding = defaultContentPadding,
    this.fillGradient,
    this.outlineColor,
    this.highlightColor,
    this.shadowColor,
    this.semanticLabel,
    super.key,
  });

  /// Insets in the original 124 × 36 five-star design.
  static const EdgeInsets defaultContentPadding = EdgeInsets.fromLTRB(
    10,
    9,
    12,
    9,
  );

  /// Gap between adjacent stars before scaling.
  static const double defaultSpacing = 3;

  /// Number of stars in the row. Must be positive.
  final int starCount;

  /// Fraction of the entire row. Values saturate at 0 and 1. NaN means 0.
  final double completion;

  /// Preferred size of the whole frame, including [contentPadding].
  /// Defaults to the natural size for [starCount]. A zero axis hides the stars.
  final Size? size;

  /// Finite, non-negative insets in design units. They scale with the stars.
  final EdgeInsets contentPadding;

  /// Optional gradient applied independently to each star.
  final Gradient? fillGradient;

  /// Overrides the theme outline on all stars, including empty ones.
  final Color? outlineColor;

  /// Overrides the reflection color on each filled portion.
  final Color? highlightColor;

  /// Overrides the shadow color and opacity on all stars.
  final Color? shadowColor;

  /// One localized image label for the row. Omit for a decorative group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (starCount <= 0) {
      throw ArgumentError.value(starCount, 'starCount', 'Must be positive.');
    }
    final Size natural = Size(
      contentPadding.horizontal +
          DsStarWidget.defaultSize * starCount +
          defaultSpacing * (starCount - 1),
      contentPadding.vertical + DsStarWidget.defaultSize,
    );
    if (!contentPadding.isNonNegative || !natural.isFinite) {
      throw ArgumentError.value(
        contentPadding,
        'contentPadding',
        'Insets must be finite and non-negative.',
      );
    }
    final Size frame = size ?? natural;
    if (!frame.isFinite || frame.width < 0 || frame.height < 0) {
      throw ArgumentError.value(
        frame,
        'size',
        'Dimensions must be finite and non-negative.',
      );
    }

    final double fraction = completion.isNaN ? 0 : completion.clamp(0.0, 1.0);
    final double total = fraction * starCount;
    final Widget group = SizedBox.fromSize(
      size: frame,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Use the actual frame after the parent has constrained the request.
          final double scale = min(
            constraints.maxWidth / natural.width,
            constraints.maxHeight / natural.height,
          );
          if (scale == 0) {
            return const SizedBox.shrink();
          }
          return Center(
            child: Padding(
              padding: contentPadding * scale,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                spacing: defaultSpacing * scale,
                children: <Widget>[
                  for (int i = 0; i < starCount; i++)
                    DsStarWidget(
                      fill: (total - i).clamp(0.0, 1.0),
                      size: DsStarWidget.defaultSize * scale,
                      fillGradient: fillGradient,
                      outlineColor: outlineColor,
                      highlightColor: highlightColor,
                      shadowColor: shadowColor,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
    final String label = semanticLabel?.trim() ?? '';
    return label.isEmpty
        ? group
        : Semantics(image: true, label: label, child: group);
  }
}
