part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

final Expando<_ErrorQueue> _errorQueues = Expando<_ErrorQueue>();

/// Capture before starting asynchronous work. Pass the same token to showError
/// and invalidate it when leaving the originating page or operation.
final class ErrorNotificationScope {
  ErrorNotificationScope._(this._generation);
  final Object? _generation;
  bool _invalid = false;
}

/// Optional notification API. No new members are required of legacy implementers.
extension ErrorNotifications on BlocUserNotifications {
  /// Submit one occurrence. An independent unscoped call belongs to the
  /// current session, even if external work began in an earlier one.
  /// A managed recovery inherits its original scope when omitted. Its
  /// original session and scope must remain valid even with an explicit scope.
  /// Capture the scope before starting work and invalidate it when the flow
  /// ends. The same operation, code, severity, interaction, scope and key
  /// identify a resident occurrence. Omit both IDs for independent calls.
  /// Banners require a condition key. Waiting counts against [validFor].
  ///
  /// ```dart
  /// final scope = app.notifications.createErrorScope();
  /// final error = await checkOperation();
  /// final result = app.notifications.showError(error, scope: scope,
  ///     operationId: operationId, deduplicationKey: attemptId);
  /// if (result == ErrorAdmission.queueFull ||
  ///     result == ErrorAdmission.unavailable ||
  ///     result == ErrorAdmission.invalidPresentation) {
  ///   keepOperationProtected();
  /// }
  /// ```
  ///
  /// Admission never grants permission to proceed. Ignore stale completions.
  /// Do not retry a rejected recovery automatically.
  ErrorAdmission showError(
    ErrorItem error, {
    ErrorNotificationScope? scope,
    String? operationId,
    String? deduplicationKey,
    ErrorPresentation? presentation,
    Duration? validFor,
  }) =>
      _errorQueues[this]?.admit(
        error,
        scope,
        operationId,
        deduplicationKey,
        presentation,
        validFor,
      ) ??
      ErrorAdmission.unavailable;

  ErrorNotificationScope createErrorScope() =>
      ErrorNotificationScope._(_errorQueues[this]?.generation);

  void invalidateScope(ErrorNotificationScope scope) =>
      _errorQueues[this]?.invalidate(scope);

  /// Cancel typed notifications without selecting an action or clearing text toasts.
  void resetErrors() => _errorQueues[this]?.reset();

  void dismissBanner(
    String key, {
    ErrorNotificationScope? scope,
    String? operationId,
  }) => _errorQueues[this]?.dismissBanner(key, scope, operationId);

  /// Includes hidden, suspended and queued presentations.
  int get errorCount => _errorQueues[this]?.entries.length ?? 0;

  bool get hasVisibleError => _errorQueues[this]?.active != null;

  /// Custom routers should consult this before leaving the current page.
  bool handleErrorBack() => _errorQueues[this]?.back() ?? false;
}

typedef _Cause = (ErrorNotificationScope?, String?, String);
typedef _Occurrence = (_Cause, ErrorLevelEnum, _Interaction, String?);

/// Shared across branches of the same managed recovery, including after await.
class _Recovery {
  _Recovery(this.generation, this.origin);
  final Object generation;
  final _Cause origin;
  bool spent = false;
}

class _Notice {
  _Notice(this.presentation, this.id, this.scope, this.deadline, this.recovery);
  final ErrorPresentation presentation;
  final _Occurrence id;
  final ErrorNotificationScope? scope;
  final Duration? deadline;
  final _Recovery recovery;
  bool loading = false;
  bool get danger => id.$2 == ErrorLevelEnum.danger;
  int get priority => danger ? -1 : id.$3.index;
}

class _ErrorQueue extends ChangeNotifier {
  _ErrorQueue(this.bloc, this.config, this.labels, this.onModal)
    : _capacity = config.capacity,
      _dangerReserve = config.dangerReserve {
    final Stopwatch clock = Stopwatch()..start();
    _now = config.elapsed ?? () => clock.elapsed;
    if (_errorQueues[bloc] != null) {
      throw StateError(
        'Mount one ErrorNotificationHost per BlocUserNotifications.',
      );
    }
    _errorQueues[bloc] = this;
  }

  final BlocUserNotifications bloc;
  ErrorNotificationConfig config;
  final int _capacity;
  final int _dangerReserve;
  final MaterialLocalizations Function() labels;
  final VoidCallback onModal;
  late final Duration Function() _now;
  final List<_Notice> entries = <_Notice>[];
  // A late callback must still be identifiable after the same BLoC remounts.
  static final Expando<Object> _zoneKeys = Expando<Object>();
  late final Object _zoneKey = _zoneKeys[bloc] ??= Object();
  static final Object _resolving = Object();
  Object generation = Object();
  Object mount = Object();
  Object? renderedModal;
  _Notice? active;
  Timer? _timer;
  bool _closed = false;

  bool get modal => active?.presentation is _ErrorDialog<Object>;

  bool _live(ErrorNotificationScope? scope, [_Recovery? chain]) =>
      !_closed &&
      (chain == null ||
          chain.generation == generation &&
              chain.origin.$1?._invalid != true) &&
      (scope == null ||
          identical(scope._generation, generation) && !scope._invalid);

  bool _expired(_Notice e, Duration now) =>
      e.deadline != null && now >= e.deadline!;

  void invalidate(ErrorNotificationScope scope) {
    if (!_live(scope)) {
      return;
    }
    scope._invalid = true;
    entries.removeWhere(
      (_Notice e) =>
          identical(e.scope, scope) || identical(e.recovery.origin.$1, scope),
    );
    refresh();
  }

  void reset() {
    generation = Object();
    entries.clear();
    refresh();
  }

  void close() {
    if (_closed) {
      return;
    }
    _closed = true;
    _errorQueues[bloc] = null;
    reset();
  }

  @override
  void dispose() {
    close();
    super.dispose();
  }

  void dismissBanner(
    String key,
    ErrorNotificationScope? scope,
    String? operation,
  ) {
    entries.removeWhere(
      (_Notice e) =>
          e.presentation is _ErrorBanner &&
          identical(e.scope, scope) &&
          e.id.$1.$2 == operation &&
          e.id.$4 == key,
    );
    refresh();
  }

  T _resolve<T>(T Function() fn) =>
      runZoned<T>(fn, zoneValues: <Object, Object>{_zoneKey: _resolving});

  void _report(Object error, StackTrace stack) {
    _resolve<void>(
      () => FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'jocaaguraarchetype notifications',
        ),
      ),
    );
  }

  void _diagnose(ErrorItem error) {
    try {
      _resolve<void>(() => config.onDiagnostic?.call(error));
    } catch (e, s) {
      _report(e, s);
    }
  }

  ErrorPresentation? _presentation(
    ErrorItem error,
    ErrorPresentation? explicit,
  ) {
    ErrorPresentation? result = explicit;
    if (result == null) {
      try {
        result = _resolve<ErrorPresentation?>(() => config.policy?.call(error));
      } catch (e, s) {
        _report(e, s);
      }
    }
    if (error.errorLevel == ErrorLevelEnum.danger) {
      if (result is _ErrorDialog<Object> && result.isValidRecovery) {
        return result;
      }
      try {
        final ErrorPresentation fallback = _resolve<ErrorPresentation>(
          () => config.dangerFallback(error),
        );
        if (fallback is _ErrorDialog<Object> && fallback.isValidRecovery) {
          return fallback;
        }
        _report(
          StateError(
            'dangerFallback requires a blocked decision with a handler '
            'and at least one non-destructive action.',
          ),
          StackTrace.current,
        );
      } catch (e, s) {
        _report(e, s);
      }
      return null;
    }
    if (result != null) {
      return result;
    }
    final String title = error.title.trim().isEmpty
        ? config.fallbackTitle ?? labels().alertDialogLabel
        : error.title;
    if (error.errorLevel == ErrorLevelEnum.severe) {
      return ErrorPresentation.dialog<bool>(
        acknowledgement: true,
        spec: DsDialogSpec<bool>.acknowledgement(
          title: title,
          acknowledgement: DsDialogAction<bool>(
            label: config.continueLabel ?? labels().continueButtonLabel,
            value: true,
          ),
        ),
      );
    }
    return ErrorPresentation.toast(title);
  }

  ErrorAdmission admit(
    ErrorItem error,
    ErrorNotificationScope? scope,
    String? operation,
    String? key,
    ErrorPresentation? explicit,
    Duration? validFor,
  ) {
    final Object? source = Zone.current[_zoneKey];
    if (identical(source, _resolving)) {
      return ErrorAdmission.recoveryCycle;
    }
    if (_closed || bloc.isDisposed) {
      return ErrorAdmission.unavailable;
    }
    final Object session = generation;
    final _Recovery? chain = source is _Recovery ? source : null;
    scope ??= chain?.origin.$1;
    final Duration start = _now();
    if (!_live(scope, chain) ||
        (validFor != null && validFor <= Duration.zero)) {
      return ErrorAdmission.stale;
    }
    if (error.errorLevel == ErrorLevelEnum.systemInfo) {
      _diagnose(error);
      return ErrorAdmission.diagnosticOnly;
    }
    final ErrorPresentation? p = _presentation(error, explicit);
    if (p == null ||
        !p._valid ||
        (operation?.trim().isEmpty ?? false) ||
        (key?.trim().isEmpty ?? false) ||
        (p is _ErrorBanner && key == null)) {
      return ErrorAdmission.invalidPresentation;
    }
    if (session != generation || !_live(scope, chain)) {
      return ErrorAdmission.stale;
    }
    _purge();
    final _Cause cause = (scope, operation, error.code);
    if (chain != null && (chain.spent || chain.origin == cause)) {
      return ErrorAdmission.recoveryCycle;
    }
    final _Occurrence id = (cause, error.errorLevel, p._kind, key);
    if ((operation != null || key != null) &&
        entries.any((_Notice e) => e.id == id)) {
      return ErrorAdmission.duplicate;
    }
    final _Notice? current = active;
    if (current != null &&
        current.presentation is! _ErrorToast &&
        p is _ErrorToast) {
      return ErrorAdmission.suppressed;
    }
    final bool replaces = current?.presentation is _ErrorToast;
    final int removed = replaces ? 1 : 0;
    final bool critical = error.errorLevel == ErrorLevelEnum.danger;
    if (entries.length - removed >= _capacity ||
        !critical &&
            entries.where((_Notice e) => !e.danger).length - removed >=
                _capacity - _dangerReserve) {
      _diagnose(
        const ErrorItem(
          code: 'notifications.queueFull',
          title: 'Notification queue full',
          description: '',
        ),
      );
      return ErrorAdmission.queueFull;
    }
    Duration? deadline = validFor == null ? null : start + validFor;
    if (p is _ErrorToast) {
      final Duration end = _now() + (p.duration ?? config.toastDuration);
      if (deadline == null || end < deadline) {
        deadline = end;
      }
    }
    if (deadline != null && _now() >= deadline) {
      return ErrorAdmission.stale;
    }
    if (replaces) {
      entries.remove(current);
    }
    chain?.spent = true;
    entries.add(
      _Notice(p, id, scope, deadline, chain ?? _Recovery(session, cause)),
    );
    refresh();
    return ErrorAdmission.accepted;
  }

  void _purge() {
    final Duration now = _now();
    if (entries.any((_Notice e) => _expired(e, now))) {
      refresh();
    }
  }

  /// Insertion order is the FIFO tie breaker. A lower rank only preempts
  /// when the current interaction permits interruption.
  void refresh() {
    _timer?.cancel();
    _timer = null;
    final Duration now = _now();
    entries.removeWhere((_Notice e) => _expired(e, now));
    _Notice? first;
    Duration? earliest;
    for (final _Notice e in entries) {
      if (first == null || e.priority < first.priority) {
        first = e;
      }
      if (e.deadline != null && (earliest == null || e.deadline! < earliest)) {
        earliest = e.deadline;
      }
    }
    if (earliest != null) {
      _timer = Timer(earliest - now, refresh);
    }
    final _Notice? old = active;
    if (old != null &&
        entries.contains(old) &&
        modal &&
        (old.id.$3 == _Interaction.decision || first?.danger != true)) {
      first = old;
    }
    if (!identical(old, first)) {
      active = first;
      mount = Object();
      if (modal) {
        onModal();
      }
    }
    notifyListeners();
  }

  bool back() {
    // Consume repeated back events until the next frame has rendered. They
    // belong to the outgoing modal, never to an unseen choice or its page.
    if (renderedModal != mount) {
      return modal || renderedModal != null;
    }
    final Object token = mount;
    final ErrorPresentation? p = active?.presentation;
    if (p is! _ErrorDialog<Object>) {
      return false;
    }
    final Object? value = p.spec.backAction?.value;
    if (value != null) {
      select(token, value);
    }
    return true;
  }

  void select(Object token, Object value) {
    _purge();
    final _Notice? entry = active;
    if (entry == null || mount != token) {
      return;
    }
    final _ErrorDialog<Object> dialog =
        entry.presentation as _ErrorDialog<Object>;
    final Object session = generation;
    entries.remove(entry);
    refresh();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (session != generation ||
          !_live(entry.scope, entry.recovery) ||
          _expired(entry, _now())) {
        return;
      }
      unawaited(_run(entry, () => dialog.deliver(value)));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _run(_Notice e, FutureOr<void> Function() action) async {
    try {
      await runZoned<Future<void>>(
        () => Future<void>.sync(action),
        zoneValues: <Object, Object>{_zoneKey: e.recovery},
      );
    } catch (error, stack) {
      if (config.onDiagnostic == null) {
        _report(error, stack);
      } else {
        _diagnose(
          const ErrorItem(
            code: 'notifications.recoveryFailed',
            title: 'Notification recovery failed',
            description: '',
          ),
        );
      }
    }
  }

  Future<void> retry(Object token) async {
    _purge();
    final _Notice? e = active;
    if (e == null || token != mount || e.loading) {
      return;
    }
    final _ErrorBanner banner = e.presentation as _ErrorBanner;
    e.loading = true;
    notifyListeners();
    await _run(e, banner.onAction!);
    if (entries.contains(e)) {
      e.loading = false;
      refresh();
    }
  }

  void dismiss(Object token) {
    if (token == mount && active?.presentation is _ErrorBanner) {
      entries.remove(active);
      refresh();
    }
  }
}
