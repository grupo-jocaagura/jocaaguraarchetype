part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// Actions from gestures or matching controller methods. Both swipes advance.
enum DsSwipeDeckAction { swipeLeft, swipeRight, tap, programmatic }

/// A completed change of the active widget, with zero-based indices.
@immutable
class DsSwipeDeckEvent {
  const DsSwipeDeckEvent({
    required this.previousIndex,
    required this.currentIndex,
    required this.action,
    this.isCompleted = false,
  });

  final int previousIndex;

  /// The destination, or the last valid index when [isCompleted] is true.
  final int currentIndex;
  final DsSwipeDeckAction action;

  /// True only on the final dismissal of a finite deck.
  final bool isCompleted;
}

/// Controls one [DsSwipeDeckWidget]. Requests while detached or busy are ignored.
class DsSwipeDeckController {
  void Function(DsSwipeDeckAction action, {int? index})? _advance;

  /// Slides the front widget to the right and reveals the next widget.
  void next() => _advance?.call(DsSwipeDeckAction.programmatic);

  /// Same motion and action as an accepted swipe to the left.
  void swipeLeft() => _advance?.call(DsSwipeDeckAction.swipeLeft);

  /// Same motion and action as an accepted swipe to the right.
  void swipeRight() => _advance?.call(DsSwipeDeckAction.swipeRight);

  /// Same motion and action as tapping the front surface.
  void tap() => _advance?.call(DsSwipeDeckAction.tap);

  /// Reveals a zero-based index in one transition, e.g. from a page indicator.
  /// The current index and indices outside the list are ignored.
  void animateTo(int index) =>
      _advance?.call(DsSwipeDeckAction.programmatic, index: index);
}

/// A stack of arbitrary widgets. Tap or swipe horizontally to advance.
///
/// Give the deck a common size, for example with [AspectRatio]. The previews
/// paint slightly above that box and the outgoing widget can paint outside it.
/// Use [previewCount] zero for transparent content that should appear alone.
///
/// Only the front widget accepts input. Its own buttons take priority over the
/// deck's tap gesture. Keep persistent data outside the deck, as widgets beyond
/// the visible stack are unmounted. Use a new key to restart at index zero.
class DsSwipeDeckWidget extends StatefulWidget {
  const DsSwipeDeckWidget({
    required this.children,
    super.key,
    this.controller,
    this.onChanged,
    this.onAction,
    this.loop = true,
    this.onCompleted,
    this.previewCount = 3,
  }) : assert(previewCount >= 0 && previewCount <= 3);

  /// Display order. Empty lists render nothing and never signal completion.
  final List<Widget> children;

  /// Wrap to the first item. A single item stays put in this default mode.
  /// When false, even a single item can be dismissed to finish the deck.
  final bool loop;

  /// Called once after the last [onAction] in finite mode. The deck then
  /// renders nothing. Use a new key to start again with the same list.
  final VoidCallback? onCompleted;

  /// Optional handle for advancing from an external action.
  final DsSwipeDeckController? controller;

  /// Receives the new zero-based index once the outgoing widget has faded.
  final ValueChanged<int>? onChanged;

  /// Called once after [onChanged], or before [onCompleted] on the last
  /// dismissal (which has no new index). Cancelled gestures emit nothing.
  final ValueChanged<DsSwipeDeckEvent>? onAction;

  /// Number of upcoming widgets visible behind the active one, from 0 to 3.
  final int previewCount;

  @override
  State<DsSwipeDeckWidget> createState() => _DsSwipeDeckWidgetState();
}

class _DsSwipeDeckWidgetState extends State<DsSwipeDeckWidget>
    with SingleTickerProviderStateMixin {
  // One timeline for the slide, brief hold and final dissolve.
  static const Interval _slide = Interval(0, 240 / 395, curve: Curves.easeOut);
  static const Interval _fade = Interval(265 / 395, 1, curve: Curves.easeOut);
  static const double _travel = 300 / 336;

  late final AnimationController _animation = AnimationController(vsync: this)
    ..addStatusListener(_finish);
  int _index = 0;
  bool _completed = false;
  bool get _canAdvance =>
      !_completed &&
      widget.children.isNotEmpty &&
      (!widget.loop || widget.children.length > 1);
  bool _dragging = false;
  double _drag = 0;
  DsSwipeDeckEvent? _pending;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    assert(widget.controller?._advance == null, 'Use one controller per deck.');
    widget.controller?._advance = _advance;
  }

  @override
  void didUpdateWidget(DsSwipeDeckWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._advance = null;
      _attach();
    }
    final int? destination = _pending?.currentIndex;
    if (widget.loop != oldWidget.loop ||
        widget.children.length != oldWidget.children.length ||
        (destination != null &&
            widget.children[destination].key !=
                oldWidget.children[destination].key) ||
        (widget.children.isNotEmpty &&
            widget.children[_index].key != oldWidget.children[_index].key)) {
      _resetMotion();
      if (_completed || _index >= widget.children.length) {
        _index = 0;
        _completed = false;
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
    _pending = null;
    _animation.reset();
  }

  void _advance(DsSwipeDeckAction action, {int? index}) {
    final int count = widget.children.length;
    if (_dragging || _animation.isAnimating || !_canAdvance) {
      return;
    }
    if (index != null && (index < 0 || index >= count || index == _index)) {
      return;
    }
    final bool last = !widget.loop && index == null && _index == count - 1;
    _settle(
      DsSwipeDeckEvent(
        previousIndex: _index,
        currentIndex: last ? _index : index ?? (_index + 1) % count,
        action: action,
        isCompleted: last,
      ),
    );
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
    _dragging = false;
    if (advance) {
      _advance(
        _drag < 0 ? DsSwipeDeckAction.swipeLeft : DsSwipeDeckAction.swipeRight,
      );
    } else {
      _settle(null);
    }
  }

  void _settle(DsSwipeDeckEvent? event) {
    _pending = event;
    // Scale the prototype's timings with the theme's regular motion duration.
    final Duration duration = _itemTokensOf(context).animationDuration;
    final int baseline =
        const ModelDsExtendedTokens().animationDuration.inMilliseconds;
    _animation.duration = duration * ((event == null ? 180 : 395) / baseline);
    _animation.forward();
  }

  void _finish(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    final DsSwipeDeckEvent? event = _pending;
    _resetMotion();
    if (event == null) {
      return;
    }
    if (event.isCompleted) {
      setState(() => _completed = true);
      widget.onAction?.call(event);
      widget.onCompleted?.call();
      return;
    }
    _index = event.currentIndex;
    widget.onChanged?.call(_index);
    widget.onAction?.call(event);
  }

  @override
  Widget build(BuildContext context) {
    if (_completed || widget.children.isEmpty) {
      return const SizedBox.shrink();
    }
    final bool enabled = _canAdvance;
    // An accepted drag can report an end even when the pointer was cancelled.
    return Listener(
      onPointerCancel: (_) => _cancelDrag(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onTap: enabled ? () => _advance(DsSwipeDeckAction.tap) : null,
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
      _dragging = false;
      _settle(null);
    }
  }

  Widget _buildStack(BuildContext context, Widget? child) {
    final double time = _animation.value;
    final double target = switch (_pending?.action) {
      null => 0,
      DsSwipeDeckAction.swipeLeft => -1,
      _ => 1,
    };
    final double progress = target == 0
        ? Curves.easeOut.transform(time)
        : _slide.transform(time);
    final double position = _drag + (target - _drag) * progress;
    final double fade = target == 0 ? 0 : _fade.transform(time);
    final int back = min(
      widget.previewCount + (position == 0 ? 0 : 1),
      widget.children.length - 1,
    );
    // During a direct jump, put the destination immediately behind the front.
    // Never mount the outgoing widget twice, even when the list wraps.
    final List<int> indices = <int>[_index];
    int next = _pending?.currentIndex ?? _index + 1;
    while (indices.length <= back) {
      if (next >= widget.children.length) {
        if (!widget.loop) {
          break;
        }
        next = 0;
      }
      if (next != _index) {
        indices.add(next);
      }
      next++;
    }
    return Stack(
      alignment: Alignment.topCenter,
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: <Widget>[
        for (int depth = indices.length - 1; depth >= 0; depth--)
          _layer(indices[depth], depth, position, fade),
      ],
    );
  }

  double _tilt(int depth) => depth == 0 ? 0 : (depth.isOdd ? -1.4 : 1.6);

  Widget _layer(int index, int depth, double position, double fade) {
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
