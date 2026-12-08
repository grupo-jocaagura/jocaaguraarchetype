# Integrar notificaciones de ErrorItem en BlocUserNotifications para 5.4.0

**Alcance congelado para 5.4.0** · Base 5.3.1 en `develop` · [PR #204](https://github.com/grupo-jocaagura/jocaaguraarchetype/pull/204) · [Commit 64d2ce1](https://github.com/grupo-jocaagura/jocaaguraarchetype/commit/64d2ce19dba47b8d7aedc7a02945d5fd61b2baf0)

Como consumidor quiero comunicar un `ErrorItem` desde cualquier módulo mediante
`app.notifications.showError(error)`, sin pasar un `BuildContext`. El arquetipo
coordina la presentación y protege la elección del usuario. El consumidor
decide qué operaciones siguen permitidas, ejecuta la recuperación y garantiza
su autorización, idempotencia y consistencia.

Se mantienen intactos `ErrorItem`, `ErrorLevelEnum`, sus formatos de datos,
los contratos anteriores y las primitivas certificadas en el
[issue #203](https://github.com/grupo-jocaagura/jocaaguraarchetype/issues/203).
El consumidor oficial de referencia y certificación es `example`. La entrega y
el cierre son independientes de Bienvenido, Okane y cualquier otro consumidor
externo. Queda fuera crear nuevas primitivas de Feedback.

Están aprobados la activación opcional con `dangerFallback` obligatorio al
habilitarla, la entrada `showError` y el uso directo de `DsDialogSpec<T>`.
Se aprueban **16 plazas, 2 de ellas reservadas para `danger`**,
**7 segundos configurables por toast** y **un aviso derivado por cadena de recuperación**.

## CP-01 — Contratos y política

Exponer la API desde `jocaaguraarchetype.dart` mediante una extensión sobre
`BlocUserNotifications`. Omitir `errorNotifications` conserva la experiencia
previa. Construir `ErrorNotificationConfig` exige `dangerFallback`. Mantener
opcionales `policy`, `onDiagnostic` y la personalización visual.

| Nivel original | Predeterminado | Variaciones y garantías |
| --- | --- | --- |
| `systemInfo` | Solo diagnóstico | Sin interfaz, anuncio, cola ni telemetría implícita. |
| `warning` | Toast prescindible | Puede ser banner o diálogo. Un guardado exitoso admite tono `success`. |
| `severe` | Reconocimiento con «Continuar» | Admite otra acción, como «Ir a pagar», o un banner según el contexto. |
| `danger` | Decisión obligatoria | Una o dos salidas de la app, sin descarte ni retroceso que elija por el usuario. |

Separar severidad, presentación, interacción e intención visual. El tono de
cada acción es independiente del mensaje. Para avisos visibles, elegir la
presentación explícita de la llamada, luego la política por código y nivel,
y por último la tabla. La política es síncrona. Si devuelve `null` o falla,
usar la tabla y reportar la excepción si la hubo.

Validar la presentación resuelta. Para `danger` exigir decisión con
`backAction == null` y manejador de elección. Si falta o es incompatible,
consultar `dangerFallback(error)` **una sola vez**. Este construye la
presentación de respaldo. Si lanza o entrega una configuración inválida,
devolver `invalidPresentation` y reportar el fallo sin abrir una UI sin salida.
`dangerFallback` garantiza la exigencia y validación de una estrategia.
El éxito de la recuperación y la protección de las operaciones de negocio
siguen a cargo del consumidor. Mostrar un respaldo nunca inicia por sí mismo
una sesión, un pago ni una navegación.

`showError` devuelve una admisión síncrona. `accepted` indica que el aviso
se presentó o quedó en espera. Los otros resultados son `diagnosticOnly`,
`duplicate`, `suppressed`, `queueFull`, `stale`, `recoveryCycle`,
`invalidPresentation` y `unavailable`. Ninguno acredita una elección ni el
éxito de una operación.

**Criterios de aceptación**

- [ ] Compilar consumidores anteriores, incluidos dobles con `implements BlocUserNotifications` e `implements AbstractAppManager`. Verificar que solo la configuración habilitada exige respaldo.
- [ ] Probar los cuatro niveles, la precedencia, la política que falla y un `systemInfo` con presentación explícita que sigue siendo invisible.
- [ ] Probar `danger` con una y dos salidas, respaldo válido, inválido y con excepción. Contar las invocaciones y comprobar que el error original y su JSON permanecen iguales.

## CP-02 — Orquestación reactiva

Mantener un coordinador por instancia del BLoC. Serializar admisiones,
selecciones, cancelaciones y vencimientos. Asignar una secuencia creciente
a cada aviso aceptado y una identidad nueva a cada montaje del mismo aviso.
La invalidación observada antes de entregar una selección tiene precedencia.

Procesar cada solicitud en este orden para que el resultado sea reproducible.

1. Comprobar reentrada, disponibilidad del host y vigencia del ámbito.
2. Separar diagnósticos, resolver la presentación y validarla.
3. Purgar avisos vencidos, descartar ciclos y buscar duplicados.
4. Calcular si se suprime el toast y si hay capacidad. Solo tras admitir el
   aviso, aplicar la interrupción permitida y actualizar la vista.

### Identidad y deduplicación

- Comparar una tupla de campos, sin concatenar cadenas. Usar instancia,
  generación de sesión, ámbito de contexto, `operationId`, código exacto,
  nivel original, interacción resuelta y `deduplicationKey`. Diferenciar
  toast, banner, reconocimiento y decisión. Los identificadores aportados
  deben ser opacos y no vacíos. Compararlos exactamente, sin usar textos,
  `meta`, igualdad de callbacks ni marcas de tiempo.
- `operationId` identifica una operación lógica. `deduplicationKey` distingue
  ocurrencias dentro de ella. Con solo operación, usar una ocurrencia
  predeterminada. Con solo clave, compararla dentro del ámbito sin operación.
  Sin ambos identificadores, cada llamada es independiente. Los toasts sin
  clave se reemplazan por recencia. Un banner requiere clave de condición.
- Buscar coincidencias activas, ocultas, suspendidas o en espera **antes**
  de comprobar capacidad. La primera conserva su posición, texto, acciones
  y vencimiento. El duplicado devuelve `duplicate` sin reiniciar nada.
  Al terminar, liberar la identidad. Una nueva ocurrencia puede usarla.
  La protección contra reentrada de recuperación se aplica por separado.

### Prioridad e interrupción

La prioridad elige **qué sigue** entre avisos vigentes. Ordenar por decisión
`danger`, demás decisiones, reconocimientos, banners y toasts. En cada grupo
gana la secuencia de admisión más antigua, salvo los toasts, donde gana el
último. Mantener un solo aviso transversal en primer plano.

| Estado actual | Al admitir un `danger` | Qué ocurre después |
| --- | --- | --- |
| Toast tipado | Retirarlo y cancelar su reloj. | No se reproduce. |
| Banner | Ocultarlo conservando identidad y estado. | Restaurarlo cuando le corresponda si sigue vigente. |
| Reconocimiento | Suspenderlo sin emitir valor ni invocar acciones. | Reanudarlo con la secuencia y el plazo originales si sigue vigente. |
| Decisión abierta, incluso con cancelación segura | Encolar el `danger`. La decisión conserva foco, opciones y resultado pendiente. | El `danger` espera hasta una elección real o una invalidación de la decisión abierta. |

Solo un `danger` suspende un reconocimiento. Los demás diálogos esperan
al modal activo. Cualquier modal oculta el banner. Un banner desplaza un toast.
Si hay un banner o modal, un toast entrante devuelve `suppressed` sin esperar.
Una suspensión invalida el montaje anterior y descarta sus resultados tardíos.
Nunca simular Atrás, «Continuar», «Cancelar» o una elección para liberar lugar.

### Vigencia y capacidad

- El toast tipado dura **7 segundos** por defecto desde su presentación,
  con duración positiva configurable. El banner dura hasta que se resuelve
  su condición, se cierra o se invalida su ámbito. `dismissBanner` se acota a
  contexto, operación y clave de condición, también mientras está oculto o
  pendiente. Repetir el cierre no tiene efecto. Una clave de condición se
  asigna a una sola condición por ámbito y operación.
- Ningún diálogo vence por inactividad. El consumidor puede acotar la vigencia
  de una ocurrencia mediante `validFor` desde su admisión. Es un límite de
  validez del contexto de negocio, independiente del tiempo visible. Usar
  reloj monotónico inyectable y considerar vencido cuando `ahora >= límite`.
  La espera y la suspensión consumen el plazo. Un plazo inicial agotado
  devuelve `stale`. Al vencer, cancelar sin elección, incluso si está visible.
  En un toast se aplica el primero de los dos vencimientos.
  Purgar al vencer y revalidar al volver del segundo plano, promover, reanudar
  y antes de entregar una acción.
- Admitir por defecto **16 avisos tipados residentes** por BLoC, incluidos
  visible, ocultos, suspendidos y pendientes. Reservar **2 de los 16** para
  `danger`. Con capacidad `N` y reserva `R`, exigir `N >= 2` y
  `1 <= R < N`. El total no supera `N` y los no críticos no superan `N - R`.
  Los diagnósticos y el canal clásico no consumen plazas. Una configuración
  fuera de esos límites debe fallar al construirse, también en producción.
- Tras purgar y deduplicar, calcular la ocupación resultante descontando
  únicamente el toast que se reemplazaría. Si no cabe, devolver `queueFull`
  y emitir un diagnóstico sin datos sensibles. Conservar el estado previo
  sin expulsar decisiones ni crear otra cola. Incluso ante saturación crítica,
  el consumidor conserva el bloqueo de negocio y define la alternativa segura.

### Prevención de ciclos

Resolver la política, el respaldo y el diagnóstico sin reentradas. Una
llamada anidada a `showError` desde esos resolutores devuelve `recoveryCycle`
sin producir otro diagnóstico recursivo. No reintentar automáticamente
acciones ni transformar sus excepciones en nuevas notificaciones.

En una recuperación, propagar la cadena causal únicamente en los límites
asíncronos controlados por el coordinador, sus callbacks y las presentaciones
que origine. Evaluar `Zone` de Dart en CP-02 sin dependencias externas.
No se garantiza propagación automática por sistemas externos, otros
aislados ni canales ajenos al coordinador. Rechazar con `recoveryCycle` una
identidad ya visitada en esa cadena, incluso tras retirar su UI. Para esta
protección usar ámbito, operación y código, independientemente del texto,
la variante y la clave de ocurrencia. Admitir como máximo **un aviso derivado**
por cadena, aunque cambie el código. El primer aviso derivado aceptado agota
el cupo compartido entre las ramas asíncronas. Los intentos rechazados no
lo consumen. Un nuevo evento externo independiente inicia su propia cadena.
Un error tardío se reporta una vez por el canal de
diagnóstico, sin cerrar ni alterar el siguiente aviso.

**Criterios de aceptación**

- [ ] Con el mismo código y clave, A/A/B en operaciones A y B admite dos avisos. Dos ocurrencias distintas en A se admiten. Con la misma clave, un cambio a `danger` no se pierde. Sin identificadores, dos decisiones no se fusionan.
- [ ] Comprobar con reloj simulado el límite exacto, la suspensión, la purga en segundo plano y que un duplicado no renueva la vigencia. Una ocurrencia vencida nunca reaparece ni ejecuta acciones.
- [ ] Admitir 14 decisiones ordinarias distintas, rechazar la 15.ª, admitir dos críticas y rechazar una tercera crítica. Un duplicado a capacidad completa sigue devolviendo `duplicate`. Liberar una plaza permite la siguiente admisión válida. Cubrir límites configurados inválidos.
- [ ] Probar las cuatro filas de interrupción, llegadas con la misma marca de tiempo y retiro de un banner oculto. Una decisión cancelable sigue pendiente al llegar un `danger`.
- [ ] Probar respaldo recursivo, A → A, A → B → A, A → B → C y dos emisiones hermanas tras un `await`. La segunda derivación se rechaza. Otra operación independiente sigue funcionando.

## CP-03 — Host de presentación

Montar un único `ErrorNotificationHost` por instancia en `JocaaguraApp`,
`JocaaguraAppWithSession` y sus fábricas `.dev`, con y sin DS. Exponer el host
para raíces propias. Sin activación, con un splash que sustituye al router sin
host propio o tras `dispose`, devolver `unavailable` sin retener solicitudes.

Reutilizar los [componentes de Feedback](https://github.com/grupo-jocaagura/jocaaguraarchetype/blob/64d2ce19dba47b8d7aedc7a02945d5fd61b2baf0/doc/ds-widget-index.md#ds.widget.dialog).

- Presentar toasts mediante `MySnackBarWidget` con `AppSnack`. Reservar espacio
  en la página para `DsBannerWidget`, sin bloquear el contenido. La carga
  evita reintentos simultáneos, mantiene el cierre independiente y exige
  una etiqueta accesible localizada.
- Usar `DsDialogSpec<T>` y `DsDialogAction<T>` directamente. Para presentación
  propia, montar `DsDialogWidget<T>` con las garantías de `showDsDialog<T>()`.
  Preservar las rutas ajenas y controlar la retirada de cada montaje por su
  identidad. Un `pop` indiscriminado puede retirar la página equivocada.
- Declarar en el adaptador si el diálogo admite suspensión por ser un
  reconocimiento. Tratarlo como decisión por defecto. Una decisión con
  cancelación segura y un reconocimiento pueden compartir `backAction` y
  disposición de botones. Esos campos por sí solos no permiten distinguirlos.
  Nunca suspender una decisión ni aceptar un `danger` suspendible.
- Aceptar una sola selección de forma síncrona. Tras retirar el modal,
  revalidar su identidad y ámbito antes de invocar `onSelected(T)`. La cola
  puede continuar sin esperar el trabajo de negocio. Una terminación externa,
  incluso si otro componente aporta un valor, no entrega una elección.
- Permitir personalizar el contenido visual manteniendo las reglas de foco,
  barrera, teclado, cierre y activación única en el presentador.

**Criterios de aceptación**

- [ ] Probar raíces estándar y propia, estado sin host, reemplazo del gestor, cambio de tema, rotación y carga de página. No debe haber suscripciones, rutas ni anuncios duplicados.
- [ ] Probar doble toque, botones distintos en el mismo frame y combinaciones de teclado, puntero y lector de pantalla. Solo la primera elección válida llega al consumidor.
- [ ] Probar foco inicial y restauración, texto al 200 %, etiquetas largas, temas claro y oscuro, pantalla estrecha y objetivos táctiles de 48 × 48 píxeles lógicos. El banner permite seguir editando.
- [ ] Probar que una respuesta de un montaje suspendido no elige en el montaje reanudado y que un reintento tardío del banner A no cierra el banner B.

## CP-04 — Navegación y sesión

La vida de cada aviso pertenece a la sesión y, opcionalmente, a un ámbito
emitido por `app.notifications.createErrorScope()` para una página, flujo u
operación. El consumidor captura ese token antes de iniciar trabajo asíncrono,
lo pasa a `showError` e invalida el ámbito cuando deja de ser válido.
Solo capturar y propagar el ámbito original desde antes de iniciar la operación
permite aislar las emisiones tardías. Sin ámbito explícito, la llamada pertenece
a la sesión vigente y no garantiza aislamiento respecto de operaciones anteriores.
Cambiar el tema,
reconstruir una página o suspender un aviso no invalida por sí solo el ámbito.

- `invalidateScope(scope)` cancela únicamente las interacciones de ese ámbito.
  Un token invalidado no se reutiliza. Una nueva entrada a la misma página
  recibe otro token. Emisiones tardías con el anterior devuelven `stale`.
- `resetErrors()` invalida la generación completa al terminar o sustituir la
  sesión. Integrarlo con el coordinador estándar y documentarlo para raíces
  propias. Desmontar el host, sustituir el BLoC o destruirlo también invalida
  el estado asociado, libera claves, temporizadores, callbacks y suscripciones.
- Cancelar avisos visibles, ocultos, suspendidos, pendientes y elecciones aún
  no entregadas. Retirar únicamente la UI afectada. La cancelación no invoca
  acciones, no concede navegación ni equivale a una salida segura elegida.
  Una recuperación ya iniciada continúa bajo responsabilidad del consumidor.
- Aplicar el [contrato de retroceso](https://github.com/grupo-jocaagura/jocaaguraarchetype/blob/64d2ce19dba47b8d7aedc7a02945d5fd61b2baf0/doc/user_back_navigation.md).
  Resolver Escape, Atrás, gestos y retroceso web gestionable según
  `spec.backAction`. Consumir el evento sin retirar la página subyacente.
  Invalidar autorizaciones previas que podrían saltarse el modal. Conservar
  la política de la app sin alternarla entre nula y no nula por aviso.
  Los reinicios programáticos de seguridad tienen precedencia.

**Criterios de aceptación**

- [ ] Con y sin política previa, cubrir sistema, barra de aplicación, gestos, Escape e historial web. Un retroceso bloqueado conserva ruta, URL y formulario. Una aprobación asíncrona anterior al modal no cambia la pila.
- [ ] Invalidar A mientras B sigue vigente. Probar el intervalo entre selección y entrega, la reentrada con un token nuevo y la emisión tardía del token anterior. A no ejecuta callbacks ni cancela B.
- [ ] Cerrar sesión con una decisión activa, un reconocimiento suspendido, un banner oculto y otra decisión en espera. Comprobar cero elecciones, cero reapariciones y ninguna acción heredada por la nueva sesión.

## CP-05 — Experiencia del consumidor

Usar `example` como consumidor oficial. Incorporar un catálogo interactivo de
escenarios simulados, sin servicios externos ni integraciones con otras apps.
Mostrar resultados de admisión, acciones y estado observable para que cada
escenario pueda repetirse y verificarse.

La configuración es opcional para la app. Al habilitarla, la función
`dangerFallback` recibe un `ErrorItem` y devuelve una presentación de decisión
segura. La política adicional devuelve `ErrorPresentation?`. Los ejemplos
ilustran el contrato que se implementaría en 5.4.0.

```dart
JocaaguraApp(
  appManager: app,
  registry: registry,
  errorNotifications: ErrorNotificationConfig(
    dangerFallback: buildSafeRecovery,
    policy: resolvePresentation,
    onDiagnostic: reportDiagnostic,
  ),
);
```

```dart
app.notifications.showToast('Cambios guardados');
app.notifications.showError(error);

final admission = app.notifications.showError(
  paymentError,
  scope: checkoutScope,
  operationId: paymentId,
  deduplicationKey: attemptId,
  presentation: ErrorPresentation.dialog<PaymentChoice>(
    spec: DsDialogSpec<PaymentChoice>.decision(
      title: 'No pudimos confirmar el pago',
      intent: ModelInteractiveSemantic.danger,
      primary: const DsDialogAction<PaymentChoice>(
        label: 'Consultar estado',
        value: PaymentChoice.checkStatus,
      ),
    ),
    onSelected: (choice) => payments.checkStatus(paymentId),
  ),
);
```

El módulo debe distinguir un aviso admitido de una operación autorizada.
En el ejemplo, la consulta se inicia únicamente por elección válida. Ante
`queueFull`, `unavailable` o `invalidPresentation`, el consumidor mantiene la
protección y decide cómo ofrecer recuperación segura. El paquete nunca deduce
una ruta, un reintento o un resultado financiero.

Conservar `notify`, `showToast`, `ToastMessage`, `toast`, `stream`, `distinctStream`,
`textStream`, `toastStream`, `msg` y `clear()`. Mantener separado el canal tipado.
Ocultar visualmente el toast clásico mientras haya un aviso transversal, sin
pausar su reloj. Solo reaparece si sigue vigente. Exponer esa visibilidad
a los shells propios. `clear()` conserva su efecto exclusivo sobre el toast clásico.

**Criterios de aceptación**

- [ ] Incluir en DartDoc y en el ejemplo activación, migración parcial, política por código, respaldo para código desconocido, ámbito de operación, manejo de admisiones y raíz propia. No introducir contratos paralelos de acciones.
- [ ] Experimentar en el catálogo con las cuatro severidades, variantes, recuperación, prioridades, deduplicación, saturación, vigencia, invalidación de sesión y contexto, navegación y funcionamiento clásico con la función deshabilitada. Contrastar las emisiones tardías con y sin el ámbito original.
- [ ] Mostrar diagnóstico invisible, toast de éxito, banner de conexión con cierre por condición, enlace con «Continuar» o «Ir a pagar» y sesión caducada con una única salida segura.
- [ ] Localizar título de respaldo, acciones, carga y cierre. Mostrar detalle solo si la app lo selecciona. Evitar exponer automáticamente `meta`, identificadores de operación, excepciones o `toString()`.
- [ ] Verificar que ningún aviso tipado emite texto clásico, que `clear()` no cierra diálogos y que un toast clásico vencido bajo un modal no reaparece. Sin activación, conservar composición, tiempos y navegación.

## CP-06 — Certificación y publicación oficial 5.4.0

**Referencia reproducida en 5.3.1** · 79 pruebas aprobadas en seis archivos
sobre `64d2ce1`. Conservar los 79 casos originales identificables aunque crezca
el total. Esta ejecución solo acredita la línea base.

```powershell
flutter test --no-pub --reporter expanded `
  test/ui/widgets/ds_dialog_widget_test.dart `
  test/ui/widgets/ds_banner_widget_test.dart `
  test/ui/widgets/my_snack_bar_widget_test.dart `
  test/domain/blocs/bloc_user_notifications_test.dart `
  test/notification_dispose_test.dart `
  test/ui/navigation/user_back_navigation_test.dart
```

**Criterios de aceptación**

- [ ] Repetir los 79 casos sin omisiones ni debilitamiento de aserciones. Registrar por separado resultados originales y nuevos de cada checkpoint, commit y versiones de Flutter y Dart.
- [ ] Ejecutar la secuencia integral de enlace visible → decisión A → duplicado de A → decisión B del mismo código y distinta operación. Aceptar una sola consulta de A. Un fallo tardío de A no altera B. Al resolver B, restaurar el enlace solo si sigue vigente. Repetir con invalidación durante B y comprobar que no hay elección ni restauración.
- [ ] Adjuntar evidencia de límites, vencimientos, ciclos y cancelación con reloj controlado. Probar en Chrome el historial y los recorridos de teclado, además de las pruebas automatizadas de navegación y accesibilidad.
- [ ] Ejecutar `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test` y las pruebas del ejemplo. Revisar la compatibilidad de API y el diff respecto a 5.3.1, incluidas las primitivas del #203.
- [ ] Certificar `example` con la dependencia local. Registrar resolución, análisis, pruebas, compilación web y recorrido del catálogo en Chrome. Preparar changelog y verificar el dry-run.
- [ ] Integrar mediante [PR a develop](https://github.com/grupo-jocaagura/jocaaguraarchetype/blob/64d2ce19dba47b8d7aedc7a02945d5fd61b2baf0/.github/workflows/validate_pr.yaml) con etiqueta `minor`. Promover de forma controlada de `develop` a `master` por PR oficial. Verificar versión, SHA, etiqueta y publicación efectiva de 5.4.0 en pub.dev según el flujo del repositorio.
- [ ] Tras publicar, certificar una copia temporal del mismo `example` con `jocaaguraarchetype: 5.4.0` exacto desde pub.dev, sin rutas locales, overrides ni resolución heredada. Verificar origen y versión resueltos, repetir análisis, pruebas, compilación y recorrido del catálogo. Adjuntar evidencias de ambas certificaciones. El cierre exige los seis checkpoints y no requiere consumidores externos.
