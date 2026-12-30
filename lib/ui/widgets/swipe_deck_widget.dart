part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// Lets an external button advance one [SwipeDeckWidget].
class SwipeDeckController {
  VoidCallback? _advance;

  /// Slides the front widget to the right. Ignored while detached or busy.
  void next() => _advance?.call();
}

/// A circular stack of arbitrary widgets. Tap or swipe horizontally to advance.
///
/// Give the deck a common size, for example with [AspectRatio]. The previews
/// paint slightly above that box and the outgoing widget can paint outside it.
/// Use [previewCount] zero for transparent content that should appear alone.
///
/// Only the front widget accepts input. Its own buttons take priority over the
/// deck's tap gesture. Keep persistent data outside the deck, as widgets beyond
/// the visible stack are unmounted. Use a new key to restart at index zero.
class SwipeDeckWidget extends StatefulWidget {
  const SwipeDeckWidget({
    required this.children,
    super.key,
    this.controller,
    this.onChanged,
    this.previewCount = 3,
  }) : assert(previewCount >= 0 && previewCount <= 3);

  /// Display order. Empty lists render nothing and a single child stays put.
  final List<Widget> children;

  /// Optional handle for advancing from an external action.
  final SwipeDeckController? controller;

  /// Receives the new zero-based index once the outgoing widget has faded.
  final ValueChanged<int>? onChanged;

  /// Number of upcoming widgets visible behind the active one, from 0 to 3.
  final int previewCount;

  @override
  State<SwipeDeckWidget> createState() => _SwipeDeckWidgetState();
}

class _SwipeDeckWidgetState extends State<SwipeDeckWidget>
    with SingleTickerProviderStateMixin {
  // One timeline for the slide, brief hold and final dissolve.
  static const Interval _slide = Interval(0, 240 / 395, curve: Curves.easeOut);
  static const Interval _fade = Interval(265 / 395, 1, curve: Curves.easeOut);
  static const double _travel = 300 / 336;

  late final AnimationController _animation = AnimationController(vsync: this)
    ..addStatusListener(_finish);
  int _index = 0;
  bool _dragging = false;
  double _drag = 0;
  double _target = 0;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    assert(widget.controller?._advance == null, 'Use one controller per deck.');
    widget.controller?._advance = _next;
  }

  @override
  void didUpdateWidget(SwipeDeckWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._advance = null;
      _attach();
    }
    if (widget.children.length != oldWidget.children.length ||
        (widget.children.isNotEmpty &&
            widget.children[_index].key != oldWidget.children[_index].key)) {
      _resetMotion();
      if (_index >= widget.children.length) {
        _index = 0;
      }
    }
  }

  @override
  void dispose() {
    widget.controller?._advance = null;
    _animation.dispose();
    super.dispose();
  }

  void _resetMotion() {
    _dragging = false;
    _drag = 0;
    _target = 0;
    _animation.reset();
  }

  void _next() {
    if (!_dragging && !_animation.isAnimating && widget.children.length > 1) {
      _settle(1);
    }
  }

  void _updateDrag(DragUpdateDetails details) {
    final double width = context.size!.width;
    if (!_dragging || width == 0) {
      return;
    }
    setState(() {
      _drag = (_drag + details.delta.dx / (width * _travel)).clamp(-1.0, 1.0);
    });
  }

  void _endDrag(DragEndDetails details) {
    if (!_dragging) {
      return;
    }
    final double velocity = details.primaryVelocity ?? 0;
    final bool advance =
        _drag.abs() * _travel >= 0.25 ||
        (velocity.abs() >= 700 && velocity.sign == _drag.sign);
    _settle(advance ? _drag.sign : 0);
  }

  void _settle(double target) {
    if (_animation.isAnimating || widget.children.length < 2) {
      return;
    }
    _dragging = false;
    _target = target;
    _animation.duration = Duration(milliseconds: target == 0 ? 180 : 395);
    _animation.forward();
  }

  void _finish(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    final bool advance = _target != 0;
    _resetMotion();
    if (advance) {
      _index = (_index + 1) % widget.children.length;
      widget.onChanged?.call(_index);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) {
      return const SizedBox.shrink();
    }
    final bool enabled = widget.children.length > 1;
    // An accepted drag can report an end even when the pointer was cancelled.
    return Listener(
      onPointerCancel: (_) => _cancelDrag(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onTap: enabled ? _next : null,
        onHorizontalDragStart: enabled
            ? (_) => _dragging = !_animation.isAnimating
            : null,
        onHorizontalDragUpdate: enabled ? _updateDrag : null,
        onHorizontalDragEnd: enabled ? _endDrag : null,
        onHorizontalDragCancel: enabled ? _cancelDrag : null,
        child: AnimatedBuilder(animation: _animation, builder: _buildStack),
      ),
    );
  }

  void _cancelDrag() {
    if (_dragging) {
      _settle(0);
    }
  }

  Widget _buildStack(BuildContext context, Widget? child) {
    final double time = _animation.value;
    final double progress = _target == 0
        ? Curves.easeOut.transform(time)
        : _slide.transform(time);
    final double position = _drag + (_target - _drag) * progress;
    final double fade = _target == 0 ? 0 : _fade.transform(time);
    final int back = min(
      widget.previewCount + (position == 0 ? 0 : 1),
      widget.children.length - 1,
    );
    return Stack(
      alignment: Alignment.topCenter,
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: <Widget>[
        for (int depth = back; depth >= 0; depth--)
          _layer(depth, position, fade),
      ],
    );
  }

  double _tilt(int depth) => depth == 0 ? 0 : (depth.isOdd ? -1.4 : 1.6);

  Widget _layer(int depth, double position, double fade) {
    final int index = (_index + depth) % widget.children.length;
    final bool front = depth == 0;
    final bool active = front && !_animation.isAnimating;
    final double progress = position.abs();
    final double offset = depth - progress;
    final double degrees = front
        ? -9 * position
        : _tilt(depth) * (1 - progress) + _tilt(depth - 1) * progress;
    final double opacity = front
        ? (1 - 0.44 * progress) * (1 - fade)
        : (depth > widget.previewCount ? progress : 1);
    return IgnorePointer(
      key: ValueKey<int>(index),
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: ExcludeFocus(
          excluding: !active,
          child: FractionalTranslation(
            translation: front
                ? Offset(_travel * position, 40 / 396 * progress)
                : Offset(0, -9 / 396 * offset),
            child: Transform.rotate(
              angle: degrees * pi / 180,
              child: Transform.scale(
                alignment: Alignment.topCenter,
                scale: front ? 1 : 1 - 26 / 336 * offset,
                child: Opacity(opacity: opacity, child: widget.children[index]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
