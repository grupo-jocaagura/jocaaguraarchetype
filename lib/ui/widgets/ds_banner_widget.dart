part of 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

/// Persistent, non-modal feedback within a page. The caller owns visibility,
/// action state and any retry or dismissal logic.
///
/// ```dart
/// DsBannerWidget(
///   title: 'Could not refresh',
///   intent: ModelInteractiveSemantic.warning,
///   actionLabel: 'Retry',
///   onAction: retry,
///   actionState: ModelInteractiveState(isLoading: refreshing),
///   loadingSemanticLabel: 'Refreshing',
///   onDismiss: hideBanner,
///   dismissSemanticLabel: 'Dismiss message',
/// )
/// ```
///
/// Omit both [actionLabel] and [onAction] for an informational message.
/// Only [onDismiss] enables the independent close control.
class DsBannerWidget extends StatelessWidget {
  const DsBannerWidget({
    required this.title,
    this.message,
    this.icon,
    this.intent = ModelInteractiveSemantic.neutral,
    this.actionLabel,
    this.onAction,
    this.actionState = const ModelInteractiveState(
      semantic: ModelInteractiveSemantic.primary,
    ),
    this.loadingSemanticLabel,
    this.onDismiss,
    this.dismissSemanticLabel,
    super.key,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final ModelInteractiveSemantic intent;
  final String? actionLabel;
  final VoidCallback? onAction;
  final ModelInteractiveState actionState;

  /// Localized progress announcement, required while the action is loading.
  final String? loadingSemanticLabel;
  final VoidCallback? onDismiss;

  /// Defaults to the localized Material close label.
  final String? dismissSemanticLabel;

  @override
  Widget build(BuildContext context) {
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'Name the banner.');
    }
    if (onDismiss != null && (dismissSemanticLabel?.trim().isEmpty ?? false)) {
      throw ArgumentError.value(
        dismissSemanticLabel,
        'dismissSemanticLabel',
        'Name the close action.',
      );
    }
    if ((actionLabel == null) != (onAction == null) ||
        (actionLabel?.trim().isEmpty ?? false)) {
      throw ArgumentError('Provide both a nonblank actionLabel and onAction.');
    }
    final String progress = loadingSemanticLabel?.trim() ?? '';
    if (onAction != null &&
        actionState.isVisible &&
        actionState.isLoading &&
        progress.isEmpty) {
      throw ArgumentError(
        'Provide a localized loadingSemanticLabel while loading.',
      );
    }
    final ThemeData theme = Theme.of(context);
    final ModelDsExtendedTokens tokens = _itemTokensOf(context);
    final _DsSurfaceAppearance appearance = _DsSurfaceAppearance.resolve(
      theme,
      DsSurfaceVariant.filled,
      intent: intent,
    );
    final String detail = message?.trim() ?? '';
    return Material(
      color: appearance.background,
      shape: _itemShape(tokens, appearance),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (icon case final IconData glyph) ...<Widget>[
                  DsIconWidget(icon: glyph, color: appearance.foreground),
                  SizedBox(width: tokens.spacingSm),
                ],
                Expanded(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title.trim(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: appearance.foreground,
                          ),
                        ),
                        if (detail.isNotEmpty) ...<Widget>[
                          SizedBox(height: tokens.spacingXs),
                          Text(
                            detail,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: appearance.foreground,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (onDismiss case final VoidCallback dismiss)
                  DsIconButtonWidget(
                    icon: Icons.close,
                    semanticLabel:
                        dismissSemanticLabel ??
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: dismiss,
                  ),
              ],
            ),
            if (onAction != null && actionState.isVisible) ...<Widget>[
              SizedBox(height: tokens.spacingSm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: DsPrimaryButtonWidget(
                  label: actionLabel!,
                  onPressed: onAction!,
                  state: actionState,
                  loadingSemanticLabel: progress,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
