import 'dart:async';

import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

/// From example/ run flutter run -d chrome -t lib/notifications_example.dart.
void main() => runApp(const NotificationCatalog());

enum _Choice { stay, pay, login, check, cancel }

enum _Group {
  levels('Severidades'),
  queue('Cola y prioridad'),
  lifecycle('Vigencia y sesión'),
  routing('Navegación y legado');

  const _Group(this.label);
  final String label;
}

const Color _ink = Color(0xff152d3b);
const Color _teal = Color(0xff006d65);
const Color _line = Color(0xffd8e2e4);
const Color _paper = Color(0xfff3f7f7);

ErrorItem _event(
  String code,
  String title, [
  ErrorLevelEnum level = ErrorLevelEnum.warning,
]) => ErrorItem(code: code, title: title, description: '', errorLevel: level);

/// The reference consumer uses the same public API as any other application.
/// All operations, including session changes and network responses, are local.
class NotificationCatalog extends StatefulWidget {
  const NotificationCatalog({super.key});
  @override
  State<NotificationCatalog> createState() => _NotificationCatalogState();
}

class _NotificationCatalogState extends State<NotificationCatalog> {
  late final PageRegistry registry = PageRegistry(<String, PageWidgetBuilder>{
    'home': _page,
    'detail': _page,
  });
  late final AppManager app = AppManager(AppConfig.dev(registry: registry));
  BlocUserNotifications get bus => app.notifications;
  final ValueNotifier<List<String>> history = ValueNotifier<List<String>>(
    <String>[],
  );
  final ValueNotifier<_Group> group = ValueNotifier<_Group>(_Group.levels);
  final Set<Timer> timers = <Timer>{};
  bool enabled = true;
  int generation = 0;

  void _log(String message) {
    if (!mounted) {
      return;
    }
    history.value = <String>[message, ...history.value.take(7)];
  }

  void _later(Duration delay, VoidCallback callback) {
    final int run = generation;
    late final Timer timer;
    timer = Timer(delay, () {
      timers.remove(timer);
      if (mounted && generation == run) {
        callback();
      }
    });
    timers.add(timer);
  }

  void _reset() {
    generation++;
    for (final Timer timer in timers) {
      timer.cancel();
    }
    timers.clear();
    bus.resetErrors();
    bus.clear();
    history.value = <String>['Simulación reiniciada'];
  }

  @override
  void dispose() {
    for (final Timer timer in timers) {
      timer.cancel();
    }
    history.dispose();
    group.dispose();
    app.dispose();
    super.dispose();
  }

  ErrorPresentation _recovery(ErrorItem error) {
    final bool session = error.code == 'session';
    return ErrorPresentation.dialog<_Choice>(
      spec: DsDialogSpec<_Choice>.decision(
        title: session ? error.title : 'No se pudo completar la operación',
        message: 'Elige una salida para continuar. Esta operación es simulada.',
        intent: ModelInteractiveSemantic.danger,
        primary: DsDialogAction<_Choice>(
          label: session ? 'Iniciar sesión' : 'Revisar operación',
          value: session ? _Choice.login : _Choice.check,
        ),
      ),
      onSelected: (_Choice value) =>
          _log(session ? 'Inicio de sesión simulado' : 'Revisión simulada'),
    );
  }

  ErrorPresentation? _policy(ErrorItem error) {
    if (error.code == 'saved') {
      return ErrorPresentation.toast(
        error.title,
        variant: AppSnackVariant.success,
      );
    }
    if (error.code == 'link') {
      return ErrorPresentation.dialog<_Choice>(
        acknowledgement: true,
        spec: DsDialogSpec<_Choice>.acknowledgement(
          title: error.title,
          message: 'Puedes consultar el enlace más tarde en tu historial.',
          intent: ModelInteractiveSemantic.success,
          icon: Icons.check_circle_outline,
          acknowledgement: const DsDialogAction<_Choice>(
            label: 'Continuar',
            value: _Choice.stay,
          ),
          action: const DsDialogAction<_Choice>(
            label: 'Ir a pagar',
            value: _Choice.pay,
          ),
        ),
        onSelected: (_Choice value) => _log(
          value == _Choice.pay
              ? 'Pago simulado abierto'
              : 'Continúas en el catálogo',
        ),
      );
    }
    return null;
  }

  late final ErrorNotificationConfig config = ErrorNotificationConfig(
    dangerFallback: _recovery,
    policy: _policy,
    continueLabel: 'Continuar',
    fallbackTitle: 'Aviso',
    loadingLabel: 'Reconectando',
    onDiagnostic: (ErrorItem item) => _log('Diagnóstico · ${item.code}'),
  );

  void _send(
    ErrorItem item, {
    String? key,
    String? operation,
    ErrorNotificationScope? scope,
    Duration? validFor,
    ErrorPresentation? presentation,
  }) {
    final ErrorAdmission result = bus.showError(
      item,
      presentation: presentation,
      operationId: operation,
      deduplicationKey: key,
      scope: scope,
      validFor: validFor,
    );
    _log('${operation ?? item.code} · ${result.name}');
  }

  void _link() => _send(
    _event('link', 'Tu enlace de pago está disponible', ErrorLevelEnum.severe),
  );
  void _session() =>
      _send(_event('session', 'Tu sesión ha caducado', ErrorLevelEnum.danger));
  void _saved() => _send(_event('saved', 'Tu información se ha guardado'));
  void _banner() {
    _send(
      _event('offline', 'Sin conexión'),
      key: 'network',
      presentation: ErrorPresentation.banner(
        title: 'Sin conexión',
        message: 'Puedes seguir editando mientras recuperas la conexión.',
        dismissible: true,
        dismissLabel: 'Cerrar aviso',
        actionLabel: 'Reintentar',
        onAction: () async {
          final int run = generation;
          await Future<void>.delayed(const Duration(milliseconds: 750));
          if (!mounted || generation != run) {
            return;
          }
          bus.dismissBanner('network');
          _log('Conexión recuperada');
        },
      ),
    );
  }

  void _payment(String operation) {
    _send(
      _event('payment', 'Pago pendiente', ErrorLevelEnum.danger),
      operation: operation,
      key: 'attempt-1',
      presentation: ErrorPresentation.dialog<_Choice>(
        spec: DsDialogSpec<_Choice>.decision(
          title: 'Pago $operation sin confirmar',
          message:
              'Consulta su estado o vuelve al pedido. No se repetirá el cobro.',
          primary: const DsDialogAction<_Choice>(
            label: 'Consultar estado',
            value: _Choice.check,
          ),
          secondary: const DsDialogAction<_Choice>(
            label: 'Volver al pedido',
            value: _Choice.cancel,
          ),
        ),
        onSelected: (_Choice value) => _log(
          '$operation · ${value == _Choice.check ? 'Estado consultado' : 'Pedido abierto'}',
        ),
      ),
    );
  }

  void _warningDecision() {
    _send(
      _event('edit', 'Cambios sin guardar'),
      presentation: ErrorPresentation.dialog<_Choice>(
        spec: DsDialogSpec<_Choice>.decision(
          title: '¿Descartar los cambios?',
          message: 'Esc equivale a cancelar.',
          intent: ModelInteractiveSemantic.warning,
          primary: const DsDialogAction<_Choice>(
            label: 'Descartar',
            value: _Choice.check,
            intent: ModelInteractiveSemantic.danger,
          ),
          secondary: const DsDialogAction<_Choice>(
            label: 'Cancelar',
            value: _Choice.cancel,
          ),
          backBehavior: DsDialogBackBehavior.secondary,
        ),
        onSelected: (_Choice value) => _log(
          value == _Choice.cancel ? 'Edición conservada' : 'Descarte simulado',
        ),
      ),
    );
  }

  void _capacity() {
    _reset();
    for (int i = 1; i <= 15; i++) {
      _send(
        _event('pending', 'Aviso $i'),
        key: 'slot-$i',
        operation: 'Aviso $i',
        presentation: ErrorPresentation.banner(
          title: 'Aviso $i de 14',
          dismissible: true,
          message: 'Usa Reiniciar para vaciar la cola.',
        ),
      );
    }
    <String>['A', 'B', 'C'].forEach(_payment);
    _log('${bus.errorCount}/16 plazas · 2 reservadas para danger');
  }

  void _late({required bool session}) {
    final ErrorNotificationScope scope = bus.createErrorScope();
    _log('Solicitud iniciada · respuesta en 2 s');
    _later(const Duration(seconds: 1), () {
      if (session) {
        bus.resetErrors();
      } else {
        bus.invalidateScope(scope);
      }
      _log(session ? 'Sesión sustituida' : 'Contexto invalidado');
    });
    _later(const Duration(seconds: 2), () {
      _send(_event('Con ámbito', 'Respuesta anterior'), scope: scope);
      _send(_event('Sin ámbito', 'La llamada pertenece a la sesión actual'));
    });
  }

  void _cycle() {
    _send(
      _event('origin', 'Recuperar'),
      presentation: ErrorPresentation.dialog<_Choice>(
        spec: DsDialogSpec<_Choice>.decision(
          title: 'Recuperación simulada',
          message: 'Se intentará repetir A y después emitir B y C.',
          primary: const DsDialogAction<_Choice>(
            label: 'Probar recuperación',
            value: _Choice.check,
          ),
        ),
        onSelected: (_Choice value) async {
          await Future<void>.value();
          if (!mounted) {
            return;
          }
          _send(_event('origin', 'A'));
          _send(_event('B', 'Primer aviso derivado'));
          _send(_event('C', 'Segundo aviso derivado'));
        },
      ),
    );
  }

  List<_Scenario> _scenarios(_Group section) => switch (section) {
    _Group.levels => <_Scenario>[
      _Scenario(
        Icons.terminal,
        'systemInfo',
        'Solo diagnóstico en el registro.',
        () => _send(_event('cache', 'Caché local', ErrorLevelEnum.systemInfo)),
      ),
      _Scenario(
        Icons.done_all,
        'warning',
        'Confirmación breve con tono de éxito.',
        _saved,
      ),
      _Scenario(
        Icons.link,
        'severe',
        'Reconocer o abrir un enlace de pago.',
        _link,
      ),
      _Scenario(
        Icons.lock_outline,
        'danger',
        'Una salida segura definida por la app.',
        _session,
      ),
      _Scenario(
        Icons.wifi_off,
        'Banner persistente',
        'Trabaja sin conexión y prueba el reintento.',
        _banner,
      ),
      _Scenario(
        Icons.edit_outlined,
        'Decisión cancelable',
        'Un warning puede solicitar una elección.',
        _warningDecision,
      ),
    ],
    _Group.queue => <_Scenario>[
      _Scenario(
        Icons.layers_outlined,
        'Prioridad',
        'El enlace se suspende tras 2 s. Vuelve al resolver el pago.',
        () {
          _link();
          _later(const Duration(seconds: 2), () => _payment('A'));
        },
      ),
      _Scenario(
        Icons.filter_2_outlined,
        'Operaciones A / A / B',
        'La segunda A se descarta. B espera su turno.',
        () {
          _payment('A');
          _payment('A');
          _payment('B');
        },
      ),
      _Scenario(
        Icons.grid_view,
        'Saturación',
        '15 banners y 3 decisiones ponen a prueba las 16 plazas.',
        _capacity,
      ),
      _Scenario(
        Icons.repeat,
        'Límite de recuperación',
        'Prueba un ciclo y dos avisos derivados.',
        _cycle,
      ),
      _Scenario(
        Icons.pause_circle_outline,
        'Decisión pendiente',
        'El pago espera a que elijas qué hacer con los cambios.',
        () {
          _warningDecision();
          _payment('B');
        },
      ),
      _Scenario(
        Icons.visibility_off_outlined,
        'Banner oculto',
        'Al resolver el pago vuelve el aviso de conexión.',
        () {
          _banner();
          _payment('A');
        },
      ),
    ],
    _Group.lifecycle => <_Scenario>[
      _Scenario(
        Icons.timer_outlined,
        'Vigencia de 3 s',
        'El aviso caduca sin elegir por ti.',
        () => _send(
          _event('expiry', 'Caduca en 3 segundos', ErrorLevelEnum.severe),
          validFor: const Duration(seconds: 3),
        ),
      ),
      _Scenario(
        Icons.hourglass_empty,
        'Vencimiento en espera',
        'Espera 3 s antes de resolver el pago. El enlace habrá vencido.',
        () {
          _payment('A');
          _send(
            _event('link', 'Enlace temporal', ErrorLevelEnum.severe),
            validFor: const Duration(seconds: 3),
          );
        },
      ),
      _Scenario(
        Icons.unpublished_outlined,
        'Invalidar contexto',
        'Compara dos respuestas tardías después de abandonar el flujo.',
        () => _late(session: false),
      ),
      _Scenario(
        Icons.person_off_outlined,
        'Cambiar sesión',
        'Compara respuestas con y sin el ámbito original.',
        () => _late(session: true),
      ),
      _Scenario(
        Icons.logout,
        'Cerrar sesión en 2 s',
        'Cancela la decisión y la cola sin elegir.',
        () {
          _link();
          _payment('A');
          _payment('B');
          _later(const Duration(seconds: 2), () {
            bus.resetErrors();
            _log('Sesión cerrada · 0 pendientes');
          });
        },
      ),
    ],
    _Group.routing => <_Scenario>[
      _Scenario(
        Icons.open_in_new,
        'Abrir detalle',
        'Prueba Atrás con una decisión obligatoria.',
        () => app.pushOnce('/detail'),
      ),
      _Scenario(
        Icons.message_outlined,
        'Toast clásico',
        'showToast sigue usando el canal de texto.',
        () {
          bus.showToast('Mensaje clásico');
          _log('showToast · clásico');
        },
      ),
      _Scenario(
        Icons.clear,
        'Limpiar toast',
        'clear solo limpia el mensaje clásico.',
        () {
          bus.clear();
          _log('clear · clásico');
        },
      ),
      _Scenario(
        Icons.toggle_on_outlined,
        enabled ? 'Deshabilitar sistema' : 'Habilitar sistema',
        'Cambia la configuración de la raíz y prueba ambos canales.',
        () {
          _reset();
          setState(() => enabled = !enabled);
          _log(enabled ? 'Sistema habilitado' : 'Solo canal clásico');
        },
      ),
      _Scenario(
        Icons.notification_add_outlined,
        'Probar showError',
        'Con la función deshabilitada devuelve unavailable.',
        _saved,
      ),
    ],
  };

  Widget _page(BuildContext context, PageModel page) {
    final bool detail = page.name == 'detail';
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: _ink,
        foregroundColor: Colors.white,
        leading: detail
            ? IconButton(
                tooltip: 'Volver',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.maybePop(context),
              )
            : const Icon(Icons.notifications_none),
        title: Text(
          detail ? 'Detalle' : 'Notificaciones',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: <Widget>[
          TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, size: 18),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            label: const Text('Reiniciar'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            children: <Widget>[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        enabled ? 'JOCAAGURA  /  5.4.0     •     ACTIVO' : 'JOCAAGURA  /  5.4.0     •     SOLO CANAL CLÁSICO',
                        style: const TextStyle(
                          color: _teal,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        detail
                            ? 'Prueba el retroceso'
                            : 'Catálogo de notificaciones',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 29,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        detail
                            ? 'Escribe algo, abre un aviso y prueba Atrás o Escape. El texto debe conservarse.'
                            : 'Elige un escenario. Todas las operaciones son locales y simuladas.',
                        style: const TextStyle(
                          color: Color(0xff476171),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (detail) ...<Widget>[
                        const TextField(
                          decoration: InputDecoration(
                            labelText: 'Borrador',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: <Widget>[
                            FilledButton(
                              onPressed: _session,
                              child: const Text('Decisión obligatoria'),
                            ),
                            OutlinedButton(
                              onPressed: _link,
                              child: const Text('Reconocimiento'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _activity(),
                      ] else
                        ValueListenableBuilder<_Group>(
                          valueListenable: group,
                          builder:
                              (
                                BuildContext context,
                                _Group selected,
                                Widget? child,
                              ) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: <Widget>[
                                        for (final _Group item in _Group.values)
                                          ChoiceChip(
                                            label: Text(item.label),
                                            showCheckmark: false,
                                            selected: item == selected,
                                            selectedColor: _teal,
                                            backgroundColor: Colors.white,
                                            labelStyle: TextStyle(
                                              color: item == selected
                                                  ? Colors.white
                                                  : _ink,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            side: const BorderSide(
                                              color: _line,
                                            ),
                                            onSelected: (_) =>
                                                group.value = item,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    LayoutBuilder(
                                      builder:
                                          (
                                            BuildContext context,
                                            BoxConstraints bounds,
                                          ) {
                                            final bool wide =
                                                bounds.maxWidth >= 900;
                                            final double width = wide
                                                ? bounds.maxWidth - 340
                                                : bounds.maxWidth;
                                            final Widget cards = SizedBox(
                                              width: width,
                                              child: Wrap(
                                                spacing: 12,
                                                runSpacing: 12,
                                                children: <Widget>[
                                                  for (final _Scenario scenario
                                                      in _scenarios(selected))
                                                    SizedBox(
                                                      width: width >= 600
                                                          ? (width - 12) / 2
                                                          : width,
                                                      child: scenario,
                                                    ),
                                                ],
                                              ),
                                            );
                                            if (wide) {
                                              return Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  cards,
                                                  const SizedBox(width: 20),
                                                  Expanded(child: _activity()),
                                                ],
                                              );
                                            }
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: <Widget>[
                                                _activity(),
                                                const SizedBox(height: 18),
                                                cards,
                                              ],
                                            );
                                          },
                                    ),
                                  ],
                                );
                              },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!ErrorNotificationHost.visibleOf(context))
            MySnackBarWidget.fromStringStream(
              responsive: app.responsive,
              toastStream: bus.textStream,
            ),
        ],
      ),
    );
  }

  Widget _activity() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _ink,
      borderRadius: BorderRadius.circular(18),
    ),
    child: ValueListenableBuilder<List<String>>(
      valueListenable: history,
      builder: (BuildContext context, List<String> messages, Widget? child) =>
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Registro de actividad',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (messages.isEmpty)
                const Text(
                  'Aquí aparecerán las admisiones y las acciones elegidas.',
                  style: TextStyle(color: Color(0xffbfd1d8), height: 1.5),
                ),
              for (int i = 0; i < messages.length; i++) ...<Widget>[
                if (i > 0) const Divider(color: Color(0xff345364), height: 22),
                Text(
                  messages[i],
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal,
                    color: i == 0 ? const Color(0xff87ebd6) : Colors.white,
                  ),
                ),
              ],
            ],
          ),
    ),
  );

  @override
  Widget build(BuildContext context) => JocaaguraApp(
    appManager: app,
    registry: registry,
    errorNotifications: enabled ? config : null,
    seedInitialFromPageManager: true,
  );
}

class _Scenario extends StatelessWidget {
  const _Scenario(this.icon, this.title, this.description, this.run);
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback run;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: _line),
    ),
    child: InkWell(
      onTap: run,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: _teal),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      color: _ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(Icons.play_circle_outline, color: _teal),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xff476171),
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
