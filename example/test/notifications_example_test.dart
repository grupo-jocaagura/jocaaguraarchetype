import 'dart:async';

import 'package:example/notifications_example.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _open(WidgetTester t) async {
  await t.binding.setSurfaceSize(const Size(1240, 900));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(const NotificationCatalog());
  await t.pumpAndSettle();
}

Future<void> _press(WidgetTester t, String label) async {
  final Finder finder = find.text(label);
  await t.ensureVisible(finder);
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('classic toast remains independent while a modal covers it', (
    WidgetTester t,
  ) async {
    await _open(t);
    final BlocUserNotifications bus = t
        .widget<JocaaguraApp>(find.byType(JocaaguraApp))
        .appManager
        .notifications;
    final List<String> messages = <String>[];
    final StreamSubscription<String> subscription = bus.textStream.listen(
      messages.add,
    );
    addTearDown(subscription.cancel);
    for (final bool expire in <bool>[false, true]) {
      bus.showToast('Classic', duration: const Duration(seconds: 4));
      await t.pumpAndSettle();
      expect(find.text('Classic'), findsOneWidget);
      await _press(t, 'danger');
      expect(find.text('Classic'), findsNothing);
      if (expire) {
        await t.pump(const Duration(seconds: 5));
      }
      await _press(t, 'Iniciar sesión');
      expect(find.text('Classic'), expire ? findsNothing : findsOneWidget);
      bus.clear();
      await t.pumpAndSettle();
    }
    expect(messages.where((String s) => s.isNotEmpty), <String>[
      'Classic',
      'Classic',
    ]);
  });

  testWidgets('four severities and controlled recovery', (
    WidgetTester t,
  ) async {
    await _open(t);
    await _press(t, 'systemInfo');
    expect(find.textContaining('diagnosticOnly'), findsOneWidget);
    await _press(t, 'warning');
    expect(find.text('Tu información se ha guardado'), findsOneWidget);
    await _press(t, 'severe');
    await _press(t, 'Ir a pagar');
    expect(find.text('Pago simulado abierto'), findsOneWidget);
    await _press(t, 'danger');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    await _press(t, 'Iniciar sesión');
    await _press(t, 'Banner persistente');
    await _press(t, 'Reintentar');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('Conexión recuperada'), findsOneWidget);
    expect(find.byType(DsBannerWidget), findsNothing);
  });

  testWidgets('A A B, saturation, cycles and delayed priority', (
    WidgetTester t,
  ) async {
    await _open(t);
    await _press(t, 'Cola y prioridad');
    await _press(t, 'Operaciones A / A / B');
    expect(find.text('A · duplicate'), findsOneWidget);
    await _press(t, 'Consultar estado');
    expect(find.text('Pago B sin confirmar'), findsOneWidget);
    await _press(t, 'Volver al pedido');
    await _press(t, 'Saturación');
    expect(find.textContaining('16/16 plazas'), findsOneWidget);
    expect(find.text('C · queueFull'), findsOneWidget);
    await _press(t, 'Volver al pedido');
    await _press(t, 'Volver al pedido');
    await _press(t, 'Reiniciar');
    await _press(t, 'Prioridad');
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await _press(t, 'Consultar estado');
    await _press(t, 'Continuar');
    await _press(t, 'Límite de recuperación');
    await _press(t, 'Probar recuperación');
    expect(find.textContaining('recoveryCycle'), findsNWidgets(2));
    await _press(t, 'Reiniciar');
  });

  testWidgets('late scoped and unscoped completions and session invalidation', (
    WidgetTester t,
  ) async {
    await _open(t);
    await _press(t, 'Vigencia y sesión');
    for (final String item in <String>[
      'Invalidar contexto',
      'Cambiar sesión',
    ]) {
      await _press(t, item);
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(find.text('Con ámbito · stale'), findsOneWidget);
      expect(find.text('Sin ámbito · accepted'), findsOneWidget);
      await _press(t, 'Reiniciar');
    }
    await _press(t, 'Cerrar sesión en 2 s');
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.text('Sesión cerrada · 0 pendientes'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets(
    'navigation retains form and disabling restores classic notifications',
    (WidgetTester t) async {
      await _open(t);
      await _press(t, 'Navegación y legado');
      await _press(t, 'Abrir detalle');
      await t.enterText(find.byType(TextField), 'Texto conservado');
      await _press(t, 'Decisión obligatoria');
      final JocaaguraThemedRouterApp root = t.widget<JocaaguraThemedRouterApp>(
        find.byType(JocaaguraThemedRouterApp),
      );
      final UserBackRouteInformationProvider provider =
          root.routeInformationProvider as UserBackRouteInformationProvider;
      await provider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/home')),
      );
      await t.pumpAndSettle();
      expect(root.appManager.pageManager.stack.top.name, 'detail');
      expect(provider.value.uri.path, '/detail');
      await _press(t, 'Iniciar sesión');
      await _press(t, 'Reconocimiento');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Texto conservado'), findsOneWidget);
      await t.tap(find.byTooltip('Volver'));
      await t.pumpAndSettle();
      await _press(t, 'Deshabilitar sistema');
      expect(find.byType(ErrorNotificationHost), findsNothing);
      await _press(t, 'Probar showError');
      expect(find.text('saved · unavailable'), findsOneWidget);
      await _press(t, 'Toast clásico');
      expect(find.text('Mensaje clásico'), findsOneWidget);
      await _press(t, 'Limpiar toast');
      await _press(t, 'Habilitar sistema');
      expect(find.byType(ErrorNotificationHost), findsOneWidget);
    },
  );
}
