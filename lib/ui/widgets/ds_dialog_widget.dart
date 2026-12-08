part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// How a decision handles Escape and local back requests.
enum DsDialogBackBehavior {
  /// Require an explicit choice, even when there is only one action.
  blocked,

  /// Return the secondary value. Use only for a safe cancellation.
  secondary,
}

/// A localized choice. The consumer handles [value] after presentation ends.
@immutable
class DsDialogAction<T extends Object> {
  const DsDialogAction({required this.label, required this.value, this.intent});

  final String label;
  final T value;

  /// A danger primary uses solid error colors independently of the message.
  final ModelInteractiveSemantic? intent;
}

/// A validated, immutable set of choices independent of error severity.
///
/// [primary] and [secondary] describe the rendered buttons. [backAction] is
/// the safe choice for Escape/back, or null to require an explicit selection.
/// Both constructors throw [ArgumentError] if that choice declares danger.
@immutable
class DsDialogSpec<T extends Object> {
  /// Acknowledge without leaving the current flow, optionally taking [action].
  DsDialogSpec.acknowledgement({
    required this.title,
    required DsDialogAction<T> acknowledgement,
    DsDialogAction<T>? action,
    this.message,
    this.icon,
    this.intent = ModelInteractiveSemantic.neutral,
  }) : primary = action ?? acknowledgement,
       secondary = action == null ? null : acknowledgement,
       backAction = acknowledgement {
    _validate();
  }

  /// Require an explicit choice unless a safe secondary action is configured.
  DsDialogSpec.decision({
    required this.title,
    required this.primary,
    this.secondary,
    this.message,
    this.icon,
    this.intent = ModelInteractiveSemantic.neutral,
    DsDialogBackBehavior backBehavior = DsDialogBackBehavior.blocked,
  }) : backAction = backBehavior == DsDialogBackBehavior.secondary
           ? secondary
           : null {
    if (backBehavior == DsDialogBackBehavior.secondary && secondary == null) {
      throw ArgumentError(
        'Secondary back behavior requires a secondary action.',
      );
    }
    _validate();
  }

  final String title;
  final String? message;
  final IconData? icon;
  final ModelInteractiveSemantic intent;
  final DsDialogAction<T> primary;
  final DsDialogAction<T>? secondary;
  final DsDialogAction<T>? backAction;

  void _validate() {
    if (title.trim().isEmpty ||
        primary.label.trim().isEmpty ||
        (secondary?.label.trim().isEmpty ?? false)) {
      throw ArgumentError('Provide a nonblank title and action labels.');
    }
    if (backAction?.intent == ModelInteractiveSemantic.danger) {
      throw ArgumentError(
        'Escape and back cannot select a destructive action.',
      );
    }
    if (secondary != null && primary.value == secondary!.value) {
      throw ArgumentError('The choices must have distinct values.');
    }
  }
}

/// Scrollable dialog content for a custom presenter.
///
/// ```dart
/// DsDialogWidget<bool>(
///   spec: DsDialogSpec<bool>.decision(
///     title: 'Sign in again',
///     primary: const DsDialogAction<bool>(label: 'Sign in', value: true),
///   ),
///   onSelected: handleChoice,
/// )
/// ```
///
/// The presenter owns the barrier, focus, dismissal and single-selection
/// guard. Use [showDsDialog] for the standard local presentation.
class DsDialogWidget<T extends Object> extends StatelessWidget {
  const DsDialogWidget({
    required this.spec,
    required this.onSelected,
    this.safeActionFocusNode,
    super.key,
  });

  final DsDialogSpec<T> spec;
  final ValueChanged<T> onSelected;

  /// Optional presenter-owned node for the action returned by Escape/back.
  final FocusNode? safeActionFocusNode;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = _itemTokensOf(context);
    final DsDialogAction<T> primary = spec.primary;
    final DsDialogAction<T>? secondary = spec.secondary;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool danger = spec.intent == ModelInteractiveSemantic.danger;
    final IconData? icon =
        spec.icon ??
        switch (spec.intent) {
          ModelInteractiveSemantic.danger => Icons.error_outline_rounded,
          ModelInteractiveSemantic.warning => Icons.warning_amber_rounded,
          _ => null,
        };
    final _DsSurfaceAppearance appearance = _DsSurfaceAppearance.resolve(
      theme,
      DsSurfaceVariant.filled,
      intent: spec.intent,
    );
    final Widget title = Semantics(
      header: true,
      namesRoute: true,
      child: Text(
        spec.title.trim(),
        style: theme.textTheme.titleLarge?.copyWith(
          color: danger ? colors.onErrorContainer : null,
        ),
      ),
    );
    final Widget actions = DsFormActionsWidget(
      primaryFocusNode: identical(spec.backAction, primary)
          ? safeActionFocusNode
          : null,
      secondaryFocusNode:
          secondary != null && identical(spec.backAction, secondary)
          ? safeActionFocusNode
          : null,
      primaryLabel: primary.label,
      primaryState: ModelInteractiveState(
        semantic: primary.intent ?? ModelInteractiveSemantic.primary,
      ),
      onPrimary: () => onSelected(primary.value),
      secondaryLabel: secondary?.label,
      secondaryState: ModelInteractiveState(
        semantic: secondary?.intent ?? ModelInteractiveSemantic.secondary,
      ),
      onSecondary: secondary == null ? null : () => onSelected(secondary.value),
    );
    return SingleChildScrollView(
      primary: false,
      padding: EdgeInsets.all(tokens.spacingLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (danger)
            Container(
              decoration: ShapeDecoration(
                color: appearance.background,
                shape: _itemShape(tokens, appearance),
              ),
              padding: EdgeInsets.all(tokens.spacing),
              child: Row(
                children: <Widget>[
                  DsIconWidget(icon: icon!, color: appearance.foreground),
                  SizedBox(width: tokens.spacingSm),
                  Expanded(child: title),
                ],
              ),
            )
          else ...<Widget>[
            if (icon != null) ...<Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CircleAvatar(
                  backgroundColor: appearance.background,
                  child: DsIconWidget(icon: icon, color: appearance.foreground),
                ),
              ),
              SizedBox(height: tokens.spacing),
            ],
            title,
          ],
          if (spec.message?.trim() case final String message
              when message.isNotEmpty) ...<Widget>[
            SizedBox(height: danger ? tokens.spacing : tokens.spacingSm),
            Text(message, style: theme.textTheme.bodyMedium),
          ],
          SizedBox(height: tokens.spacingLg),
          if (primary.intent == ModelInteractiveSemantic.danger)
            Theme(
              data: theme.copyWith(
                colorScheme: colors.copyWith(
                  errorContainer: colors.error,
                  onErrorContainer: colors.onError,
                ),
              ),
              child: actions,
            )
          else
            actions,
        ],
      ),
    );
  }
}

/// Present one local modal and return its first choice, or null on external
/// removal. Only explicit approval should authorize a destructive operation.
///
/// ```dart
/// final bool? leave = await showDsDialog<bool>(
///   context: context,
///   spec: DsDialogSpec<bool>.decision(
///     title: 'Discard changes?',
///     primary: const DsDialogAction<bool>(label: 'Leave', value: true),
///     secondary: const DsDialogAction<bool>(label: 'Cancel', value: false),
///     backBehavior: DsDialogBackBehavior.secondary,
///   ),
/// );
/// if (leave == true) await discardChanges();
/// ```
///
/// Handles back delivered to the modal route. Application-level routing and
/// session protection remain with the caller. Run asynchronous work after
/// awaiting the result. Each call presents a separate route. The caller owns
/// deduplication across calls. An external pop, even with a value, returns null.
Future<T?> showDsDialog<T extends Object>({
  required BuildContext context,
  required DsDialogSpec<T> spec,
}) async {
  T? selection;
  final TextScaler scaler = MediaQuery.textScalerOf(context);
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  final DialogRoute<T> route = DialogRoute<T>(
    context: context,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    barrierDismissible: false,
    traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
    requestFocus: true,
    builder: (BuildContext context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: _DsModal<T>(
        spec: spec,
        onSelected: (T value) => selection = value,
      ),
    ),
  );
  // Wait for removal before handing off to business logic. Unlike popped,
  // completed also settles when the navigator itself is disposed.
  unawaited(navigator.push<T>(route));
  await route.completed;
  return selection;
}

class _DsModal<T extends Object> extends StatefulWidget {
  const _DsModal({required this.spec, required this.onSelected});
  final DsDialogSpec<T> spec;
  final ValueChanged<T> onSelected;

  @override
  State<_DsModal<T>> createState() => _DsModalState<T>();
}

class _DsModalState<T extends Object> extends State<_DsModal<T>> {
  final FocusNode _content = FocusNode(skipTraversal: true);
  final FocusNode _safeAction = FocusNode();
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _finished || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      (widget.spec.backAction == null ? _content : _safeAction).requestFocus();
    });
  }

  @override
  void dispose() {
    _content.dispose();
    _safeAction.dispose();
    super.dispose();
  }

  void _select(T result) {
    if (!mounted || _finished || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _finished = true;
    widget.onSelected(result);
    Navigator.of(context).pop<T>();
  }

  void _back() {
    final DsDialogAction<T>? action = widget.spec.backAction;
    if (action != null) {
      _select(action.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<T>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, T? result) {
        if (didPop) {
          _finished = true;
        } else {
          _back();
        }
      },
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _back,
        },
        child: Dialog(
          constraints: const BoxConstraints(maxWidth: 560),
          insetPadding: EdgeInsets.all(_itemTokensOf(context).spacing),
          child: Focus(
            focusNode: _content,
            child: DsDialogWidget<T>(
              spec: widget.spec,
              onSelected: _select,
              safeActionFocusNode: _safeAction,
            ),
          ),
        ),
      ),
    );
  }
}
