# Inventario de Feedback para notificaciones de ErrorItem

**Base 5.3.1 en develop.** El [PR #204](https://github.com/grupo-jocaagura/jocaaguraarchetype/pull/204)
integró los diálogos y el banner del [issue #203](https://github.com/grupo-jocaagura/jocaaguraarchetype/issues/203).
El [issue #205](https://github.com/grupo-jocaagura/jocaaguraarchetype/issues/205)
integra estas primitivas en [ErrorNotificationHost](../lib/ui/widgets/error_notification_host.dart).
Consulta el [alcance congelado](error-notifications-proposal.md) y el
[catálogo de referencia](../example/README.md#notificaciones-transversales-540).

## Componentes que ya podemos consumir

| Necesidad | API disponible | Responsabilidad del consumidor o del host |
| --- | --- | --- |
| Diagnóstico | Sin widget | Entregar `systemInfo` al receptor configurado sin anunciarlo ni mostrarlo. |
| Aviso temporal | [MySnackBarWidget y AppSnack](../lib/ui/widgets/my_snack_bar_widget.dart) | Usar `snacks` para mantener el tono. El host lo retira al vencer. |
| Condición persistente | [DsBannerWidget](../lib/ui/widgets/ds_banner_widget.dart) | Reservar espacio en el contenido. Controlar vigencia, carga, reintento y cierre por separado. |
| Reconocimiento | [DsDialogSpec<T>.acknowledgement](../lib/ui/widgets/ds_dialog_widget.dart) | Ofrecer reconocimiento y, opcionalmente, una acción principal. Atrás y Escape reconocen. |
| Decisión | [DsDialogSpec<T>.decision](../lib/ui/widgets/ds_dialog_widget.dart) | Declarar una o dos salidas. El retroceso se bloquea por defecto. La secundaria solo puede actuar como cancelación segura. |
| Presentación local | [showDsDialog<T>](../lib/ui/widgets/ds_dialog_widget.dart) | Invocar desde un contexto con navegador. Cada llamada abre una ruta. `null` indica retirada externa sin elección. |
| Presentación propia | [DsDialogWidget<T>](../lib/ui/widgets/ds_dialog_widget.dart) | Conservar barrera, foco, selección única, retirada y `spec.backAction` en el presentador. |

Consultar el [índice del DS](ds-widget-index.md#ds.widget.dialog) y la
[galería de Feedback](../example/lib/ds_feedback_catalog.dart). Los botones,
la disposición adaptable y los iconos ya forman parte de los componentes.
La integración puede reutilizar `DsDialogAction<T>` y `ModelInteractiveSemantic`
sin duplicar widgets por nivel.

## Escenarios para revisar

| Mensaje | Nivel | Presentación e intención | Resultado esperado |
| --- | --- | --- | --- |
| Datos guardados | `warning` | Toast de éxito | Desaparece sin interrumpir. |
| Sin conexión | `warning` | Banner de advertencia | Permite editar. Se retira al recuperar la conexión. |
| Cambios sin guardar | `warning` | Decisión con cancelación segura | Atrás equivale a «Cancelar». Solo «Salir» autoriza abandonar el formulario. |
| Enlace de pago disponible | `severe` | Reconocimiento de éxito | «Continuar» conserva los datos. «Ir a pagar» abre el enlace una sola vez. |
| Sesión caducada | `danger` | Decisión obligatoria | Una única salida, «Iniciar sesión», sin cierre genérico. |
| Pago sin confirmar | `danger` | Decisión obligatoria | «Consultar estado» o «Volver al pedido». El módulo protege la operación pendiente. |

La confirmación de salida pertenece a la [política del router](user_back_navigation.md)
cuando esta necesita esperar un resultado. La admisión de un aviso en la cola
nunca equivale al consentimiento del usuario.

## Migración gradual

Mantén `showToast` y `clear()` en los módulos existentes. Para activar el canal
tipado pasa `errorNotifications: config` a `JocaaguraApp`,
`JocaaguraAppWithSession` o sus fábricas `.dev`. La configuración exige una
salida segura incluso para un código crítico desconocido.

Una recuperación `danger` exige decisión bloqueada, manejador y al menos
una acción no destructiva. Se valida el `intent` de cada acción por separado.
Una acción marcada `ModelInteractiveSemantic.danger` es destructiva. Al omitir
el tono se aplican los valores del DS, `primary` o `secondary`. El tono del
mensaje no altera esta regla. Si la presentación explícita o la política solo
ofrece acciones destructivas, se consulta `dangerFallback` una vez. Si tampoco
cumple el contrato, la admisión devuelve `invalidPresentation` sin abrir el
diálogo. El consumidor garantiza el efecto real de cada acción.

```dart
ErrorNotificationConfig buildConfig(Future<void> Function() review) {
  return ErrorNotificationConfig(
    fallbackTitle: 'Aviso',
    continueLabel: 'Continuar',
    loadingLabel: 'Cargando',
    policy: (error) => error.code == 'saved'
        ? ErrorPresentation.toast('Guardado', variant: AppSnackVariant.success)
        : null,
    dangerFallback: (_) => ErrorPresentation.dialog<bool>(
      spec: DsDialogSpec<bool>.decision(
        title: 'Operación pendiente',
        primary: const DsDialogAction<bool>(label: 'Revisar', value: true),
      ),
      onSelected: (_) => review(),
    ),
  );
}
```

Para avisos inmediatos basta `app.notifications.showError(error)`. Para trabajo
asíncrono captura `final scope = app.notifications.createErrorScope()` antes de
iniciarlo. Conserva el token en el flujo y llama a `invalidateScope(scope)`
al abandonarlo. Propágalo también al resolver la operación.

```dart
final result = app.notifications.showError(
  error,
  scope: scope,
  operationId: paymentId,
  deduplicationKey: attemptId,
);
```

- `accepted` permite presentar o encolar. Solo una elección entregada inicia la
  acción. La app sigue protegiendo la operación y verifica su resultado.
- `duplicate` conserva el primer aviso. `suppressed` descarta un toast que
  quedaría oculto. `diagnosticOnly` no ocupa una plaza.
- `stale` descarta una respuesta caducada. Una emisión externa independiente
  sin token pertenece a la sesión vigente aunque la operación empezara en otra.
  En una recuperación gestionada, la cadena conserva la generación de sesión
  y el ámbito originales después de cada `await`. Si se omite el token, la
  derivación hereda ese ámbito. Un token explícito añade su propia condición
  de vigencia. Invalidar el origen cancela también la derivación pendiente.
- Ante `queueFull`, `unavailable` o `invalidPresentation`, conserva el bloqueo
  necesario y ofrece una salida segura desde el propio flujo. Ante
  `recoveryCycle`, detén la cadena. El coordinador usa `Zone` para limitar a
  un aviso derivado las ramas de sus callbacks, incluidos sus `await`. Otros
  aislados y sistemas externos requieren correlación explícita del consumidor.

El host mantiene 16 avisos por defecto, con dos plazas reservadas para
`danger`. Un toast dura siete segundos salvo configuración o vencimiento
anterior. Un banner requiere una clave. Al resolver la condición, llama a
`dismissBanner` con el mismo ámbito, operación y clave. Las decisiones ya
abiertas conservan el turno. Para que un reconocimiento pueda suspenderse
declara `acknowledgement: true` junto con `DsDialogSpec.acknowledgement`.

### Configuración durante la vida del coordinador

El coordinador fija `capacity`, `dangerReserve` y el reloj monotónico
`elapsed` al montarse. Reconstruir el host con otra configuración conserva
estos tres valores, los avisos residentes y sus plazos. `resetErrors()`
invalida la sesión y limpia la cola sin cambiar esos parámetros. Para aplicar
otros límites o reloj se requiere un nuevo montaje, que invalida los avisos
y ámbitos anteriores. La política, el respaldo y la duración predeterminada
del toast se consultan en cada nueva admisión. Un cambio de duración deja
intactos los plazos ya calculados.

## Raíz propia

Instala un solo host debajo del tema y las localizaciones. Si la aplicación
ya usa la integración estándar, omite este paso.

```dart
Widget buildRoot(AbstractAppManager app, ErrorNotificationConfig config, Widget home) {
  return MaterialApp(
    home: home,
    builder: (context, child) {
      app.responsive.setSizeFromContext(context);
      return ErrorNotificationHost(
        notifications: app.notifications,
        responsive: app.responsive,
        config: config,
        child: child!,
      );
    },
  );
}
```

En un router propio consulta `app.notifications.handleErrorBack()` antes de
autorizar el retroceso. Si devuelve `true`, el host consumió el evento.
Al cerrar o sustituir la sesión llama a `app.notifications.resetErrors()`.
El wrapper de sesión estándar lo hace automáticamente. En un shell propio
oculta el toast clásico cuando `ErrorNotificationHost.visibleOf(context)`
sea verdadero y deja correr su temporizador. Sin host, incluido un splash que
sustituya al router, `showError` devuelve `unavailable`.
