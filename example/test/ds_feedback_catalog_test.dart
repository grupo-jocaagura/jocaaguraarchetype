import 'package:example/ds_gallery_example.dart';
import 'package:example/ds_widget_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the gallery opens both theme previews for every Feedback page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DsGalleryExampleApp());
    await tester.pump();
    final BlocGallery bloc = tester
        .widget<DsGalleryPage>(find.byType(DsGalleryPage))
        .bloc!;
    final List<ModelDsGalleryPageEntry> pages = bloc.state.pages
        .where((ModelDsGalleryPageEntry page) => page.section == 'Feedback')
        .toList();
    expect(pages.map((ModelDsGalleryPageEntry page) => page.id), <String>[
      'ds.widget.dialog',
      'ds.widget.banner',
      'ds.widget.snack_bar',
    ]);
    for (final ModelDsGalleryPageEntry page in pages) {
      bloc.goToIndex();
      await tester.pump();
      final DsGalleryIndexPage index = tester.widget<DsGalleryIndexPage>(
        find.byType(DsGalleryIndexPage),
      );
      index.onGoTo(index.state.indexOfPage(page));
      await tester.pump();
      expect(find.text('Texto al 200 %'), findsNWidgets(2));
      expect(find.text('Usage'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('dialog preview returns cancellation and payment selections', (
    WidgetTester tester,
  ) async {
    await _preview(tester, 'dialog');
    await tester.tap(find.text('Cambios sin guardar'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Resultado: Cancelar'), findsOneWidget);
    await tester.tap(find.text('Enlace de pago disponible').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ir a pagar').last);
    await tester.pumpAndSettle();
    expect(find.text('Resultado: Ir a pagar'), findsOneWidget);
  });

  testWidgets('danger previews distinguish deletion from signing in', (
    WidgetTester tester,
  ) async {
    await _preview(tester, 'dialog');
    await tester.tap(find.text('¿Eliminar el borrador?'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Resultado: Cancelar'), findsOneWidget);
    await tester.tap(find.text('Sesión caducada'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Resultado: Iniciar sesión'), findsOneWidget);
  });

  testWidgets('banner preview supports retry, dismissal and re-opening', (
    WidgetTester tester,
  ) async {
    await _preview(tester, 'banner');
    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(find.byType(DsLoadingWidget), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('No fue posible actualizar los datos'), findsOneWidget);
    expect(find.byIcon(Icons.sync_problem), findsOneWidget);
    expect(find.textContaining('Revisa tu conexión'), findsOneWidget);
    await tester.tap(find.byType(DsIconButtonWidget));
    await tester.pump();
    expect(find.byType(DsBannerWidget), findsNothing);
    await tester.tap(find.text('Mostrar aviso'));
    await tester.pump();
    expect(find.byType(DsBannerWidget), findsOneWidget);
  });

  testWidgets('toast preview clears the last message after its timeout', (
    WidgetTester tester,
  ) async {
    await _preview(tester, 'snack_bar');
    await tester.tap(find.text('Confirmación'));
    await tester.pumpAndSettle();
    expect(find.text('Guardado'), findsOneWidget);
    await tester.tap(find.text('Advertencia'));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión'), findsNothing);
  });
}

Future<void> _preview(WidgetTester tester, String id) async {
  final DsWidgetCatalogEntry entry = dsWidgetCatalog.singleWhere(
    (DsWidgetCatalogEntry item) => item.anatomy.id == 'ds.widget.$id',
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: defaultModelDesignSystem().toThemeData(
        brightness: Brightness.light,
      ),
      home: Scaffold(
        body: SingleChildScrollView(child: Builder(builder: entry.preview)),
      ),
    ),
  );
}
