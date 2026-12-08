part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// Mount once under the app's theme and localizations. The standard app
/// wrappers install this automatically when errorNotifications is provided.
/// Custom routers should forward user back to [ErrorNotifications.handleErrorBack].
/// Call [ErrorNotifications.resetErrors] on logout or account replacement.
/// Hide legacy toasts using [visibleOf] without pausing their timers.
///
/// ```dart
/// MaterialApp(
///   home: const HomePage(),
///   builder: (context, child) {
///     app.responsive.setSizeFromContext(context);
///     return ErrorNotificationHost(
///       notifications: app.notifications,
///       responsive: app.responsive,
///       config: config,
///       child: child!,
///     );
///   },
/// );
/// ```
class ErrorNotificationHost extends StatefulWidget {
  const ErrorNotificationHost({
    required this.notifications,
    required this.responsive,
    required this.config,
    required this.child,
    this.delegate,
    super.key,
  });

  final BlocUserNotifications notifications;
  final BlocResponsive responsive;
  final ErrorNotificationConfig config;
  final Widget child;
  final MyAppRouterDelegate? delegate;

  /// Hide a custom legacy toast while an error occupies the foreground.
  static bool visibleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ErrorVisibility>()?.visible ??
      false;

  @override
  State<ErrorNotificationHost> createState() => _ErrorNotificationHostState();
}

class _ErrorVisibility extends InheritedWidget {
  const _ErrorVisibility({required this.visible, required super.child});
  final bool visible;
  @override
  bool updateShouldNotify(_ErrorVisibility oldWidget) =>
      visible != oldWidget.visible;
}

class _ErrorNotificationHostState extends State<ErrorNotificationHost>
    with WidgetsBindingObserver {
  late _ErrorQueue queue;
  FocusNode? _restore;
  bool _hadModal = false;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _attach();
  }

  void _attach() {
    queue = _ErrorQueue(
      widget.notifications,
      widget.config,
      () => MaterialLocalizations.of(context),
      () => widget.delegate?._invalidateBack(),
    );
    widget.delegate?._notifications = queue;
    queue.addListener(_changed);
  }

  void _detach(MyAppRouterDelegate? delegate) {
    if (delegate?._notifications == queue) {
      delegate?._notifications = null;
    }
    queue.removeListener(_changed);
    queue.dispose();
  }

  @override
  void didUpdateWidget(ErrorNotificationHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.notifications, oldWidget.notifications) ||
        widget.delegate != oldWidget.delegate) {
      _detach(oldWidget.delegate);
      _attach();
    } else {
      queue.config = widget.config;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      queue.refresh();
    }
  }

  void _changed() {
    // A page may emit or invalidate while its subtree is building/disposed.
    if (_scheduled) {
      return;
    }
    _scheduled = true;
    scheduleMicrotask(() {
      _scheduled = false;
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detach(widget.delegate);
    super.dispose();
  }

  Widget _content(ErrorPresentation p, Widget child) =>
      widget.config.contentBuilder?.call(context, p, child) ?? child;

  @override
  Widget build(BuildContext context) {
    final _Notice? entry = queue.active;
    final ErrorPresentation? p = entry?.presentation;
    final Object token = queue.mount;
    final bool modal = queue.modal;
    queue.renderedModal = modal ? token : null;
    if (modal && !_hadModal) {
      _restore = FocusManager.instance.primaryFocus;
    } else if (!modal && _hadModal) {
      final FocusNode? restore = _restore;
      _restore = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !queue.modal &&
            restore?.context?.mounted == true &&
            restore!.canRequestFocus) {
          restore.requestFocus();
        }
      });
    }
    _hadModal = modal;
    final Widget view = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ExcludeSemantics(
          excluding: modal,
          child: ExcludeFocus(
            excluding: modal,
            child: Column(
              children: <Widget>[
                if (p is _ErrorBanner)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * .45,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: SafeArea(
                        bottom: false,
                        child: _content(
                          p,
                          DsBannerWidget(
                            key: ObjectKey(token),
                            title: p.title,
                            message: p.message,
                            intent: p.intent,
                            actionLabel: p.actionLabel,
                            actionState: ModelInteractiveState(
                              isLoading: entry!.loading,
                              semantic: ModelInteractiveSemantic.primary,
                            ),
                            loadingSemanticLabel:
                                p.loadingLabel ??
                                widget.config.loadingLabel ??
                                MaterialLocalizations.of(context)
                                    .refreshIndicatorSemanticLabel,
                            onAction: p.onAction == null
                                ? null
                                : () => queue.retry(token),
                            onDismiss: p.dismissible
                                ? () => queue.dismiss(token)
                                : null,
                            dismissSemanticLabel: p.dismissLabel,
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: _ErrorVisibility(
                    visible: p != null,
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (p is _ErrorToast)
          _content(
            p,
            IgnorePointer(
              child: MySnackBarWidget(
                key: ObjectKey(token),
                responsive: widget.responsive,
                snacks: Stream<AppSnack?>.value(
                  AppSnack(message: p.title, variant: p.variant),
                ),
              ),
            ),
          ),
        if (p is _ErrorDialog<Object>) ...<Widget>[
          const ModalBarrier(dismissible: false, color: Colors.black54),
          _ErrorModal(
            key: ObjectKey(token),
            dialog: p,
            content: _content,
            onChoice: (Object value) => queue.select(token, value),
            onBack: () {
              if (queue.mount == token) {
                queue.back();
              }
            },
          ),
        ],
      ],
    );
    if (ModalRoute.of(context) == null) {
      // The app builder sits above Navigator. Banner tooltips still need
      // their own overlay, independent of the page's route stack.
      return Overlay.wrap(child: view);
    }
    return PopScope<Object?>(
      canPop: !modal,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && queue.mount == token) {
          queue.back();
        }
      },
      child: view,
    );
  }
}

class _ErrorModal extends StatefulWidget {
  const _ErrorModal({
    required this.dialog,
    required this.onChoice,
    required this.onBack,
    required this.content,
    super.key,
  });
  final _ErrorDialog<Object> dialog;
  final ValueChanged<Object> onChoice;
  final VoidCallback onBack;
  final Widget Function(ErrorPresentation, Widget) content;

  @override
  State<_ErrorModal> createState() => _ErrorModalState();
}

class _ErrorModalState extends State<_ErrorModal> {
  final FocusNode _safe = FocusNode();
  final FocusNode _body = FocusNode(skipTraversal: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        (widget.dialog.spec.backAction == null ? _body : _safe).requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _safe.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: FocusScope(
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
        },
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          child: Dialog(
            constraints: const BoxConstraints(maxWidth: 560),
            insetPadding: EdgeInsets.all(_itemTokensOf(context).spacing),
            child: Focus(
              focusNode: _body,
              child: widget.content(
                widget.dialog,
                DsDialogWidget<Object>(
                  spec: widget.dialog.spec,
                  onSelected: widget.onChoice,
                  safeActionFocusNode: _safe,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
