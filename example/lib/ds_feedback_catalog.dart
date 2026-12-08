part of 'ds_widget_catalog.dart';

final List<DsWidgetCatalogEntry> _feedbackEntries = <DsWidgetCatalogEntry>[
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.dialog',
      'DsDialogWidget',
      'Typed acknowledgements and decisions with one or two choices.',
      <String>[
        'Use showDsDialog for local focus, back handling and a single result.',
        'Only the consumer can declare a safe cancellation.',
        'Use danger on a message for risk and on a primary action for destruction.',
        'Run asynchronous work after a choice.',
      ],
      <String>[
        'textTheme.titleLarge',
        'colorScheme.errorContainer',
        'colorScheme.error',
        'spacingLg',
      ],
    ),
    family: 'Feedback',
    snippet: '''
final bool? leave = await showDsDialog<bool>(
  context: context,
  spec: DsDialogSpec<bool>.decision(
    title: 'Cambios sin guardar',
    intent: ModelInteractiveSemantic.warning,
    primary: const DsDialogAction<bool>(
      label: 'Salir',
      value: true,
      intent: ModelInteractiveSemantic.danger,
    ),
    secondary: const DsDialogAction<bool>(label: 'Cancelar', value: false),
    backBehavior: DsDialogBackBehavior.secondary,
  ),
);
return leave == true;''',
    preview: (BuildContext context) =>
        const _FeedbackPreview(child: _DialogPreview()),
  ),
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.banner',
      'DsBannerWidget',
      'Persistent page feedback with independent retry and dismissal.',
      <String>[
        'Keep the page interactive and let the owner remove the banner.',
        'Localize the action, loading state and close label.',
      ],
      <String>['textTheme.titleMedium', 'semantic.warningContainer', 'spacing'],
    ),
    family: 'Feedback',
    snippet: '''
DsBannerWidget(
  title: 'Sin conexión',
  message: 'Puedes seguir editando.',
  intent: ModelInteractiveSemantic.warning,
  actionLabel: 'Reintentar',
  onAction: retry,
  actionState: ModelInteractiveState(isLoading: busy),
  loadingSemanticLabel: 'Reconectando',
  onDismiss: hideBanner,
  dismissSemanticLabel: 'Cerrar aviso',
)''',
    preview: (BuildContext context) =>
        const _FeedbackPreview(child: _BannerPreview()),
  ),
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.snack_bar',
      'MySnackBarWidget',
      'Temporary feedback announced without moving focus.',
      <String>[
        'Send a typed AppSnack to retain its visual intent.',
        'The stream owner hides the message by emitting null.',
      ],
      <String>['colorScheme.tertiaryContainer', 'textTheme.bodyMedium'],
    ),
    family: 'Feedback',
    snippet: '''
MySnackBarWidget(
  responsive: responsive,
  snacks: snacks.stream,
  onDismissRequested: () => snacks.add(null),
)''',
    preview: (BuildContext context) =>
        const _FeedbackPreview(child: _SnackPreview()),
  ),
];

class _FeedbackPreview extends StatefulWidget {
  const _FeedbackPreview({required this.child});
  final Widget child;

  @override
  State<_FeedbackPreview> createState() => _FeedbackPreviewState();
}

class _FeedbackPreviewState extends State<_FeedbackPreview> {
  bool _large = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final Widget content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Texto al 200 %'),
            value: _large,
            onChanged: (bool? value) => setState(() => _large = value ?? false),
          ),
          MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: _large ? const TextScaler.linear(2) : null),
            child: widget.child,
          ),
        ],
      );
      // The two gallery panels can each be narrower than a phone.
      if (constraints.maxWidth >= 280) {
        return content;
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: 280, child: content),
      );
    },
  );
}

const DsDialogAction<String> _continue = DsDialogAction<String>(
  label: 'Continuar',
  value: 'Continuar',
);
const DsDialogAction<String> _signIn = DsDialogAction<String>(
  label: 'Iniciar sesión',
  value: 'Iniciar sesión',
);
final List<DsDialogSpec<String>> _scenarios = <DsDialogSpec<String>>[
  DsDialogSpec<String>.acknowledgement(
    title: 'Informe disponible',
    acknowledgement: _continue,
  ),
  DsDialogSpec<String>.acknowledgement(
    title: 'Enlace de pago disponible',
    message: 'Puedes realizar el pago ahora o continuar después.',
    icon: Icons.link,
    acknowledgement: _continue,
    action: const DsDialogAction<String>(
      label: 'Ir a pagar',
      value: 'Ir a pagar',
    ),
  ),
  DsDialogSpec<String>.decision(
    title: 'Cambios sin guardar',
    message: 'Si sales, perderás los cambios realizados.',
    intent: ModelInteractiveSemantic.warning,
    icon: Icons.warning_amber,
    primary: const DsDialogAction<String>(
      label: 'Salir',
      value: 'Salir',
      intent: ModelInteractiveSemantic.danger,
    ),
    secondary: const DsDialogAction<String>(
      label: 'Cancelar',
      value: 'Cancelar',
    ),
    backBehavior: DsDialogBackBehavior.secondary,
  ),
  DsDialogSpec<String>.decision(
    title: '¿Eliminar el borrador?',
    message: 'Se perderá todo el contenido del borrador. Esta acción no se puede deshacer.',
    intent: ModelInteractiveSemantic.danger,
    primary: const DsDialogAction<String>(
      label: 'Eliminar borrador',
      value: 'Eliminar borrador',
      intent: ModelInteractiveSemantic.danger,
    ),
    secondary: const DsDialogAction<String>(
      label: 'Cancelar',
      value: 'Cancelar',
    ),
    backBehavior: DsDialogBackBehavior.secondary,
  ),
  DsDialogSpec<String>.decision(
    title: 'Sesión caducada',
    message: 'Para continuar, vuelve a iniciar sesión.',
    icon: Icons.lock_outline,
    intent: ModelInteractiveSemantic.danger,
    primary: _signIn,
  ),
  DsDialogSpec<String>.decision(
    title: 'Sesión caducada con dos destinos',
    message: 'Vuelve a iniciar sesión o sal de esta cuenta.',
    icon: Icons.lock_outline,
    intent: ModelInteractiveSemantic.danger,
    primary: _signIn,
    secondary: const DsDialogAction<String>(
      label: 'Salir de la cuenta',
      value: 'Salir de la cuenta',
    ),
  ),
];

class _DialogPreview extends StatefulWidget {
  const _DialogPreview();

  @override
  State<_DialogPreview> createState() => _DialogPreviewState();
}

class _DialogPreviewState extends State<_DialogPreview> {
  String _result = 'Sin elección';

  Future<void> _show(DsDialogSpec<String> spec) async {
    final String? selected = await showDsDialog<String>(
      context: context,
      spec: spec,
    );
    if (mounted) {
      setState(() => _result = selected ?? 'Sin elección');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Semantics(liveRegion: true, child: Text('Resultado: $_result')),
      for (final DsDialogSpec<String> spec in _scenarios)
        Padding(
          padding: EdgeInsets.only(top: context.dsTokens.spacingSm),
          child: DsSecondaryButtonWidget(
            label: spec.title,
            onPressed: () => _show(spec),
          ),
        ),
      SizedBox(height: context.dsTokens.spacing),
      const Text('Contenido en un presentador propio'),
      DsDialogWidget<String>(
        spec: _scenarios[1],
        onSelected: (String value) => setState(() => _result = value),
      ),
    ],
  );
}

class _BannerPreview extends StatefulWidget {
  const _BannerPreview();

  @override
  State<_BannerPreview> createState() => _BannerPreviewState();
}

class _BannerPreviewState extends State<_BannerPreview> {
  Timer? _retry;
  bool _visible = true;
  bool _failed = false;

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  void _retryNow() {
    _retry?.cancel();
    setState(() {
      _retry = Timer(
        const Duration(seconds: 2),
        () => setState(() => _failed = true),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      if (_visible)
        DsBannerWidget(
          title: _failed
              ? 'No fue posible actualizar los datos'
              : 'Sin conexión',
          message: _failed
              ? 'Tus cambios siguen sin sincronizarse. Revisa tu conexión y vuelve a intentarlo.'
              : 'Puedes seguir editando mientras recuperas la conexión.',
          icon: _failed ? Icons.sync_problem : Icons.cloud_off,
          intent: _failed
              ? ModelInteractiveSemantic.danger
              : ModelInteractiveSemantic.warning,
          actionLabel: 'Reintentar',
          actionState: ModelInteractiveState(
            isLoading: _retry?.isActive ?? false,
          ),
          loadingSemanticLabel: 'Reconectando',
          onAction: _retryNow,
          onDismiss: () {
            _retry?.cancel();
            setState(() => _visible = false);
          },
          dismissSemanticLabel: 'Cerrar aviso',
        )
      else
        DsSecondaryButtonWidget(
          label: 'Mostrar aviso',
          onPressed: () => setState(() => _visible = true),
        ),
      const TextField(decoration: InputDecoration(labelText: 'Borrador')),
    ],
  );
}

class _SnackPreview extends StatefulWidget {
  const _SnackPreview();

  @override
  State<_SnackPreview> createState() => _SnackPreviewState();
}

class _SnackPreviewState extends State<_SnackPreview> {
  final StreamController<AppSnack?> _snacks = StreamController<AppSnack?>();
  final BlocResponsive _responsive = BlocResponsive();
  Timer? _timer;

  void _show(AppSnack? snack) {
    _timer?.cancel();
    _snacks.add(snack);
    if (snack != null) {
      _timer = Timer(const Duration(seconds: 4), () => _snacks.add(null));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_snacks.close());
    _responsive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      _responsive.setSize(Size(constraints.maxWidth, 320));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DsPrimaryButtonWidget(
            label: 'Confirmación',
            onPressed: () => _show(AppSnack.success('Guardado')),
          ),
          SizedBox(height: context.dsTokens.spacingSm),
          DsSecondaryButtonWidget(
            label: 'Advertencia',
            onPressed: () => _show(AppSnack.warning('Sin conexión')),
          ),
          SizedBox(
            height: 140,
            child: MySnackBarWidget(
              responsive: _responsive,
              snacks: _snacks.stream,
              onDismissRequested: () => _show(null),
            ),
          ),
        ],
      );
    },
  );
}
