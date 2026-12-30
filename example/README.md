# jocaagura archetype

Este ejemplo usa **5.5.0** por ruta local (`..`). Requiere Flutter >=3.50.0
y Dart >=3.14.0 <4.0.0. Ejecuta `flutter pub get` desde `example/` antes
de abrir la [galería DS](#galería-ds-autocontenida), la [baraja circular](#baraja-de-widgets)
o la [encuesta con navegación finita](#encuesta-de-sabores).

## Baraja de widgets

Desde `example/` ejecuta `flutter run -d chrome -t lib/swipe_deck_example.dart`.
En el [ejemplo](lib/swipe_deck_example.dart), toca el corazón para marcar un
favorito sin avanzar. Toca el fondo, arrastra a cualquier lado o pulsa
**Siguiente** para ver la próxima ficha. La última vuelve a la primera.
Pulsa un punto para ir directamente a esa ficha con `deck.animateTo(index)`.
El texto inferior identifica el origen del último cambio.

```dart
// Conserva el controlador en el State de la pantalla.
final DsSwipeDeckController deck = DsSwipeDeckController();

Widget viewer(List<Widget> pages, ValueChanged<int> onChanged) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      AspectRatio(
        aspectRatio: 336 / 396,
        child: DsSwipeDeckWidget(
          controller: deck,
          onChanged: onChanged,
          children: pages,
        ),
      ),
      DsPrimaryButtonWidget(label: 'Siguiente', onPressed: deck.next),
    ],
  );
}
```

La pantalla decide las dimensiones, el contenido de cada ficha y cómo usar
el índice que entrega `onChanged` al terminar la animación. El índice comienza
en cero. Un arrastre de un cuarto del ancho o un gesto rápido en la misma
dirección completa la salida. Al soltar antes, la ficha regresa a su sitio.

Si necesitas distinguir las acciones, usa `onAction`. El [contrato de la
baraja](../doc/ds-widget-index.md#ds.widget.swipe_deck) explica qué evento
recibe la pantalla por cada gesto.

Deja espacio encima para las tres vistas previas o usa `previewCount: 0`
si las fichas son transparentes. Guarda los datos persistentes en la pantalla
o en tu BLoC, ya que los widgets fuera de la pila visible se desmontan.

## Encuesta de sabores

Desde `example/` ejecuta `flutter run -d chrome -t lib/swipe_deck_survey_example.dart`.
La [encuesta](lib/swipe_deck_survey_example.dart) usa `DsSwipeDeckWidget` con
`loop: false`. Sus diez preguntas admiten los mismos gestos y botones DS.

| Respuesta | Gesto | Método del controlador |
| --- | --- | --- |
| No | Arrastrar a la izquierda | `swipeLeft()` |
| No sé | Tocar la ficha | `tap()` |
| Sí | Arrastrar a la derecha | `swipeRight()` |

La pantalla guarda cada respuesta en memoria desde `onAction`, usando
`event.previousIndex` para identificar la pregunta. Al salir la última ficha,
`onCompleted` muestra las cantidades y los porcentajes. **Repetir encuesta**
limpia las respuestas y vuelve a montar la baraja.

## Notificaciones transversales 5.4.0

Este es el consumidor oficial de referencia del [issue #205](https://github.com/grupo-jocaagura/jocaaguraarchetype/issues/205).
Desde `example/` ejecuta el catálogo independiente. Los pagos, la sesión y la red
son simulaciones locales. **Reiniciar** cancela los temporizadores del escenario
y limpia ambos canales.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome -t lib/notifications_example.dart
flutter build web --release -t lib/notifications_example.dart
```

| Sección | Recorrido de revisión |
| --- | --- |
| Severidades | Compara el diagnóstico del registro, el guardado, el enlace y la sesión caducada. Prueba el reintento del banner y la cancelación con Escape. |
| Cola y prioridad | Deja abierto el enlace dos segundos. Resuelve el pago y comprueba que vuelve el enlace. Prueba A/A/B, las 16 plazas, la decisión pendiente y el límite de recuperación. |
| Vigencia y sesión | Espera el vencimiento en pantalla y en cola. Invalida el contexto o cambia la sesión. El registro debe mostrar `stale` con el ámbito original y `accepted` sin él. |
| Navegación y legado | Escribe en Detalle. Usa Atrás y Escape con la decisión abierta. Conserva el texto al reconocer el aviso. Deshabilita el sistema y compara `showError` con el toast clásico. |

En [notifications_example.dart](lib/notifications_example.dart), `config` activa
el host. `_policy` elige la presentación por código y `_recovery` incluye la
salida para códigos desconocidos. `_late` captura el ámbito **antes** de iniciar
la operación. `_send` registra la admisión. El catálogo no concede permisos ni
reintenta pagos. La [guía de consumo](../doc/error-notification-widgets.md)
incluye la migración gradual y la instalación en una raíz propia.

## Certificación de la dependencia

Antes de publicar, comprueba en `pubspec.lock` la versión 5.5.0 con origen
`path` y ruta `..`. Guarda los resultados del análisis, pruebas, compilación
y recorrido de Chrome junto con las versiones del SDK y el SHA probado.

Después de la publicación oficial, copia los archivos versionados del mismo
`example` a un directorio temporal fuera del repositorio. Para las pruebas
de la galería copia también `doc/ds-widget-index.md` como dato de prueba en
el directorio hermano `doc/`. No copies fuentes del paquete, archivos de
resolución, compilaciones ni overrides. Sustituye la dependencia por
`jocaaguraarchetype: 5.5.0` exacta y repite los comandos anteriores. Verifica
en el lock la versión, `source: hosted` y el origen pub.dev, y en
`.dart_tool/package_config.json` que el paquete procede de la caché hospedada.
Registra el resultado por separado del ensayo local.

## Galería DS autocontenida

Desde esta carpeta:

```sh
flutter pub get
flutter run -d chrome -t lib/ds_gallery_example.dart
flutter build web --release -t lib/ds_gallery_example.dart
```

No requiere sesión ni backend. Usa el DS por defecto, un índice por familias y
previews simultáneas en claro y oscuro. Incluye iconos pasivos, superficies,
estados interactivos y los tres widgets de `text_responsive` reexportados.
Cada nueva entrada muestra anatomía, reglas, tokens y uso mínimo.

En **Icons**, abre `DsStarWidget` para comparar el relleno parcial y el
contorno en ambos temas. En `DsGroupStarWidget`, el 90 % llena cuatro
estrellas y media de cinco. Mueve el deslizador, pulsa **Repetir** y desactiva
**Animar** para comparar con el modo estático predeterminado. Con movimiento
reducido, el grupo muestra el resultado final de inmediato.

Las familias **DS Typography** y **Grid items** muestran los 15 roles de Material,
texto en línea y párrafos, carga y botones con estados en grilla. Cada panel
permite probar la selección del botón de forma independiente.

El catálogo local está en `lib/ds_widget_catalog.dart`; conserva el mismo ID
entre anatomía, entrada y [documentación](../doc/ds-widget-index.md).
Los botones y textos de **Local demonstrations** son clases exclusivas del ejemplo.
La app crea y libera su propio `BlocGallery`.

## Validación local

El ejemplo usa `material_ui` en sus imports.
Consulta la [guía de migración](../doc/migration-5.md) para la dependencia oficial
domain 2.0.0 y las condiciones previas a la publicación.

Desde esta carpeta, valida con `flutter pub get`, `flutter analyze`, `flutter test` y
`flutter build web --release`. Las pruebas de componentes y navegación se
ejecutan desde la raíz con `flutter test`.

## jocaaguraApp

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
