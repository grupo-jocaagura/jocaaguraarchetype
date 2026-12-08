part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// Admission concerns presentation only. It never authorizes a business operation.
enum ErrorAdmission {
  accepted,
  diagnosticOnly,
  duplicate,
  suppressed,
  queueFull,
  stale,
  recoveryCycle,
  invalidPresentation,
  unavailable,
}

/// Wrap the standard visual content without owning dismissal or navigation.
typedef ErrorContentBuilder = Widget Function(
  BuildContext context,
  ErrorPresentation presentation,
  Widget child,
);

/// Opt in at the application root. [dangerFallback] must supply a blocked
/// decision with a handler and at least one non-destructive action. Only
/// an action with intent ModelInteractiveSemantic.danger is destructive.
/// The app still owns authorization and recovery.
/// Validation cannot guarantee success or protect business operations.
/// Keep existing showToast calls while opting in on JocaaguraApp or
/// JocaaguraAppWithSession. Omit the configuration for the legacy shell.
///
/// ```dart
/// final config = ErrorNotificationConfig(
///   policy: (error) => error.code == 'saved'
///       ? ErrorPresentation.toast('Saved', variant: AppSnackVariant.success)
///       : null,
///   dangerFallback: (error) => ErrorPresentation.dialog<bool>(
///     spec: DsDialogSpec<bool>.decision(
///       title: 'This operation requires attention',
///       primary: const DsDialogAction<bool>(label: 'Review', value: true),
///     ),
///     onSelected: (_) => openSafeReview(),
///   ),
/// );
/// JocaaguraApp(appManager: app, registry: registry, errorNotifications: config);
/// ```
///
/// The fallback also covers unknown danger codes. A single derived notice
/// is allowed per recovery chain. Dart zones carry that budget through
/// managed callbacks and their awaits, never across arbitrary external systems.
///
/// The coordinator captures [capacity], [dangerReserve] and [elapsed] when
/// mounted. Rebuilding the host or resetting the session preserves all three.
/// Remounting creates a new coordinator and invalidates previous notices and
/// scopes. Updated policy, fallback and [toastDuration] apply to new admissions
/// without changing existing deadlines.
class ErrorNotificationConfig {
  ErrorNotificationConfig({
    required this.dangerFallback,
    this.policy,
    this.onDiagnostic,
    this.contentBuilder,
    this.capacity = 16,
    this.dangerReserve = 2,
    this.toastDuration = const Duration(seconds: 7),
    this.elapsed,
    this.fallbackTitle,
    this.continueLabel,
    this.loadingLabel,
  }) {
    if (capacity < 2 ||
        dangerReserve < 1 ||
        dangerReserve >= capacity ||
        toastDuration <= Duration.zero) {
      throw ArgumentError('Invalid capacity, reserve or toast duration.');
    }
    for (final String? label in <String?>[
      fallbackTitle,
      continueLabel,
      loadingLabel,
    ]) {
      if (label != null && label.trim().isEmpty) {
        throw ArgumentError('Labels must not be blank.');
      }
    }
  }

  final ErrorPresentation Function(ErrorItem) dangerFallback;
  final ErrorPresentation? Function(ErrorItem)? policy;

  /// Receives systemInfo and sanitized queue or recovery failures. Avoid
  /// forwarding confidential fields from the original event.
  final void Function(ErrorItem)? onDiagnostic;
  final ErrorContentBuilder? contentBuilder;
  final int capacity;
  final int dangerReserve;
  final Duration toastDuration;

  /// Monotonic elapsed time for deterministic testing. Defaults to a stopwatch.
  final Duration Function()? elapsed;
  final String? fallbackTitle;
  final String? continueLabel;
  final String? loadingLabel;
}

/// A presentation independent of the original severity. Dialog values flow
/// through the existing DS contract and never enter ErrorItem or route history.
sealed class ErrorPresentation {
  const ErrorPresentation._();

  factory ErrorPresentation.toast(
    String message, {
    AppSnackVariant variant,
    Duration? duration,
  }) = _ErrorToast;

  factory ErrorPresentation.banner({
    required String title,
    String? message,
    ModelInteractiveSemantic intent,
    String? actionLabel,
    FutureOr<void> Function()? onAction,
    bool dismissible,
    String? loadingLabel,
    String? dismissLabel,
  }) = _ErrorBanner;

  /// Only mark an acknowledgement as [acknowledgement] when it is safe to
  /// suspend it. A cancellable decision also has a back action.
  static ErrorPresentation dialog<T extends Object>({
    required DsDialogSpec<T> spec,
    FutureOr<void> Function(T)? onSelected,
    bool acknowledgement = false,
  }) => _ErrorDialog<T>(spec, onSelected, acknowledgement);

  /// The localized title or short toast text.
  String get title;
  _Interaction get _kind;
  bool get _valid;
}

enum _Interaction { decision, acknowledgement, banner, toast }

final class _ErrorToast extends ErrorPresentation {
  const _ErrorToast(
    this.title, {
    this.variant = AppSnackVariant.warning,
    this.duration,
  }) : super._();
  @override
  final String title;
  final AppSnackVariant variant;
  final Duration? duration;
  @override
  _Interaction get _kind => _Interaction.toast;
  @override
  bool get _valid =>
      title.trim().isNotEmpty &&
      (duration == null || duration! > Duration.zero);
}

final class _ErrorBanner extends ErrorPresentation {
  const _ErrorBanner({
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.intent = ModelInteractiveSemantic.warning,
    this.dismissible = false,
    this.loadingLabel,
    this.dismissLabel,
  }) : super._();
  @override
  final String title;
  final String? message;
  final String? actionLabel;
  final FutureOr<void> Function()? onAction;
  final ModelInteractiveSemantic intent;
  final bool dismissible;
  final String? loadingLabel;
  final String? dismissLabel;
  @override
  _Interaction get _kind => _Interaction.banner;
  @override
  bool get _valid =>
      title.trim().isNotEmpty &&
      (actionLabel == null) == (onAction == null) &&
      (actionLabel?.trim().isNotEmpty ?? true) &&
      (loadingLabel?.trim().isNotEmpty ?? true) &&
      (dismissLabel?.trim().isNotEmpty ?? true);
}

final class _ErrorDialog<T extends Object> extends ErrorPresentation {
  const _ErrorDialog(this.spec, this.onSelected, this.acknowledgement)
    : super._();
  final DsDialogSpec<T> spec;
  final FutureOr<void> Function(T)? onSelected;
  final bool acknowledgement;
  @override
  String get title => spec.title;
  @override
  _Interaction get _kind =>
      acknowledgement ? _Interaction.acknowledgement : _Interaction.decision;
  @override
  bool get _valid => acknowledgement
      ? spec.backAction != null &&
            (spec.secondary == null || onSelected != null)
      : onSelected != null;
  bool get isValidRecovery =>
      !acknowledgement &&
      spec.backAction == null &&
      onSelected != null &&
      (spec.primary.intent != ModelInteractiveSemantic.danger ||
          (spec.secondary != null &&
              spec.secondary!.intent != ModelInteractiveSemantic.danger));

  FutureOr<void> deliver(Object value) => onSelected?.call(value as T);
}
