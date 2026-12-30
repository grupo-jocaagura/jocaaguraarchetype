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
/// Set [animate] to play a progressive fill and one synchronized turn on
/// entry and increases. Decreases drain from the displayed value without
/// celebrating. Reduced motion always shows the final state.
/// Invalid geometry or animation parameters throw [ArgumentError] on build.
class DsGroupStarWidget extends StatelessWidget {
  const DsGroupStarWidget({
    required this.starCount,
    required this.completion,
    this.size,
    this.contentPadding = defaultContentPadding,
    this.animate = defaultAnimate,
    this.initialScale = defaultInitialScale,
    this.peakScale = defaultPeakScale,
    this.fillDuration = defaultFillDuration,
    this.celebrationDuration = defaultCelebrationDuration,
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

  static const bool defaultAnimate = false;
  static const double defaultInitialScale = 0.5;
  static const double defaultPeakScale = 1.2;
  static const Duration defaultFillDuration = Duration(milliseconds: 900);
  static const Duration defaultCelebrationDuration = Duration(
    milliseconds: 450,
  );

  /// Number of stars in the row. Must be positive.
  final int starCount;

  /// Fraction of the entire row. Values saturate at 0 and 1. NaN means 0.
  final double completion;

  /// Preferred size of the whole frame, including [contentPadding].
  /// Defaults to the natural size for [starCount]. A zero axis hides the stars.
  final Size? size;

  /// Finite, non-negative insets in design units. They scale with the stars.
  final EdgeInsets contentPadding;

  /// Opts into motion. Unchanged completion values do not restart the sequence.
  final bool animate;

  /// Positive scale at entry, at most 1. Layout dimensions are unchanged.
  final double initialScale;

  /// Finite scale of at least 1 reached even by a partially filled star.
  final double peakScale;

  /// Time spent filling or draining. Zero skips this phase.
  final Duration fillDuration;

  /// Time for the group turn and return to normal size. Zero skips the turn.
  final Duration celebrationDuration;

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

    if (!initialScale.isFinite || initialScale <= 0 || initialScale > 1) {
      throw ArgumentError.value(
        initialScale,
        'initialScale',
        'Must be in (0, 1].',
      );
    }
    if (!peakScale.isFinite || peakScale < 1) {
      throw ArgumentError.value(
        peakScale,
        'peakScale',
        'Must be finite and at least 1.',
      );
    }
    if (fillDuration.isNegative || celebrationDuration.isNegative) {
      throw ArgumentError('Animation durations cannot be negative.');
    }
    final bool play =
        animate && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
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
              child: play
                  ? _AnimatedStarRow(
                      key: ValueKey<int>(starCount),
                      group: this,
                      scale: scale,
                    )
                  : _row(scale),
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

  double get _fraction => completion.isNaN ? 0 : completion.clamp(0.0, 1.0);

  Widget _row(double scale, [_StarFrame? frame]) {
    final double total = (frame?.fraction ?? _fraction) * starCount;
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      spacing: defaultSpacing * scale,
      children: List<Widget>.generate(starCount, (int i) {
        final Widget star = DsStarWidget(
          fill: (total - i).clamp(0.0, 1.0),
          size: DsStarWidget.defaultSize * scale,
          fillGradient: fillGradient,
          outlineColor: outlineColor,
          highlightColor: highlightColor,
          shadowColor: shadowColor,
        );
        if (frame == null) {
          return star;
        }
        final double zoom = frame.scales[i];
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.rotationZ(frame.turns * 2 * pi)
            ..scaleByDouble(zoom, zoom, 1, 1),
          child: star,
        );
      }),
    );
  }
}

typedef _StarFrame = ({double fraction, double turns, List<double> scales});

class _AnimatedStarRow extends StatefulWidget {
  const _AnimatedStarRow({required this.group, required this.scale, super.key});

  final DsGroupStarWidget group;
  final double scale;

  @override
  State<_AnimatedStarRow> createState() => _AnimatedStarRowState();
}

class _AnimatedStarRowState extends State<_AnimatedStarRow>
    with SingleTickerProviderStateMixin {
  // A short wind-up, a fast turn and a small overshoot before landing.
  static const Cubic _spin = Cubic(0.42, -0.16, 0.24, 1.18);
  late final AnimationController _clock = AnimationController(vsync: this);
  late _StarFrame _start;
  late double _fillEnd;

  @override
  void initState() {
    super.initState();
    final DsGroupStarWidget group = widget.group;
    _start = (
      fraction: 0,
      turns: 0,
      scales: List<double>.filled(group.starCount, group.initialScale),
    );
    if (group._fraction == 0) {
      _clock.value = 1;
    } else {
      _play(celebrate: true);
    }
  }

  @override
  void didUpdateWidget(_AnimatedStarRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double target = widget.group._fraction;
    final double previous = oldWidget.group._fraction;
    if (target == previous) {
      return;
    }
    // A new target can arrive midway through either phase.
    _start = _frame(oldWidget.group);
    _play(celebrate: target > previous && target > _start.fraction);
  }

  void _play({required bool celebrate}) {
    final DsGroupStarWidget group = widget.group;
    final Duration duration =
        group.fillDuration +
        (celebrate ? group.celebrationDuration : Duration.zero);
    if (duration == Duration.zero) {
      _clock.value = 1;
      return;
    }
    _fillEnd = group.fillDuration.inMicroseconds / duration.inMicroseconds;
    _clock
      ..duration = duration
      ..forward(from: 0);
  }

  _StarFrame _frame(DsGroupStarWidget group) {
    final double target = group._fraction;
    if (_clock.value == 1) {
      return (
        fraction: target,
        turns: 0,
        scales: List<double>.filled(group.starCount, 1),
      );
    }
    final double t = _clock.value;
    final double progress = t >= _fillEnd
        ? 1
        : Curves.easeInOut.transform(t / _fillEnd);
    final double fraction = progress == 1
        ? target
        : _start.fraction + (target - _start.fraction) * progress;
    final double spin = t <= _fillEnd ? 0 : (t - _fillEnd) / (1 - _fillEnd);
    // Finish an interrupted rotation by the shortest path to upright.
    final double residual = _start.turns - _start.turns.round();
    final double turns = residual * (1 - progress) + _spin.transform(spin);
    final double settle = Curves.easeInOutCubic.transform(spin);
    final List<double> scales = List<double>.generate(group.starCount, (int i) {
      final double from = _start.scales[i];
      if (_fillEnd == 1) {
        return from + (1 - from) * progress;
      }
      final double end = (target * group.starCount - i).clamp(0.0, 1.0);
      final double begin = (_start.fraction * group.starCount - i).clamp(
        0.0,
        1.0,
      );
      // Normalize each star against its own target, including the last fraction.
      final double growth = end == 0
          ? 0
          : end == begin
          ? progress
          : ((fraction * group.starCount - i - begin) / (end - begin)).clamp(
              0.0,
              1.0,
            );
      final double peak = from + (group.peakScale - from) * growth;
      return peak + (1 - peak) * settle;
    });
    return (fraction: fraction, turns: turns, scales: scales);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    builder: (BuildContext context, Widget? child) => widget.group._row(
      widget.scale,
      _clock.value == 1 ? null : _frame(widget.group),
    ),
  );

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }
}
