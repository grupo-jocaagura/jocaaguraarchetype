import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('invalid content and incomplete actions fail in build', (
    WidgetTester tester,
  ) async {
    for (final DsBannerWidget banner in <DsBannerWidget>[
      const DsBannerWidget(title: '  '),
      const DsBannerWidget(title: 'Offline', actionLabel: 'Retry'),
      DsBannerWidget(title: 'Offline', onAction: () {}),
      DsBannerWidget(title: 'Offline', actionLabel: ' ', onAction: () {}),
      for (final String? label in <String?>[null, ' '])
        DsBannerWidget(
          title: 'Offline',
          actionLabel: 'Retry',
          onAction: () {},
          actionState: const ModelInteractiveState(isLoading: true),
          loadingSemanticLabel: label,
        ),
      DsBannerWidget(
        title: 'Offline',
        onDismiss: () {},
        dismissSemanticLabel: ' ',
      ),
    ]) {
      await _render(tester, banner);
      expect(tester.takeException(), isArgumentError);
    }
  });

  testWidgets(
    'a live message leaves the focused editor available across updates',
    (WidgetTester tester) async {
      final FocusNode focus = FocusNode();
      addTearDown(focus.dispose);
      Future<void> render(String message) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                DsBannerWidget(title: message, icon: Icons.cloud_off),
                TextField(focusNode: focus),
              ],
            ),
          ),
        ),
      );
      await render('Offline');
      await tester.enterText(find.byType(TextField), 'Draft');
      await tester.pump();
      final Finder status = find.bySemanticsLabel('Offline');
      final int id = tester.getSemantics(status).id;
      expect(tester.getSemantics(status).flagsCollection.isLiveRegion, isTrue);
      await render('Offline');
      expect(tester.getSemantics(status).id, id);
      await render('Connected');
      await tester.pump(const Duration(minutes: 1));
      expect(focus.hasFocus, isTrue);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('Connected'), findsOneWidget);
      expect(find.byType(DsIconButtonWidget), findsNothing);
      expect(find.byType(DsPrimaryButtonWidget), findsNothing);
    },
  );

  testWidgets('retry and close are independent and controlled by the owner', (
    WidgetTester tester,
  ) async {
    int retries = 0;
    int dismissals = 0;
    Future<void> render(ModelInteractiveState state) => _render(
      tester,
      DsBannerWidget(
        title: 'Could not refresh',
        actionLabel: 'Retry',
        actionState: state,
        onAction: () => retries++,
        loadingSemanticLabel: 'Refreshing',
        onDismiss: () => dismissals++,
        dismissSemanticLabel: 'Dismiss notice',
      ),
    );
    final Finder retry = find.bySemanticsLabel('Retry');
    final Finder close = find.bySemanticsLabel('Dismiss notice');
    await render(const ModelInteractiveState());
    await tester.tap(retry);
    expect(retries, 1);
    expect(dismissals, 0);
    for (final ModelInteractiveState state in const <ModelInteractiveState>[
      ModelInteractiveState(isLoading: true),
      ModelInteractiveState(isEnabled: false),
    ]) {
      await render(state);
      expect(
        tester
            .getSemantics(retry)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
      if (state.isLoading) {
        expect(tester.getSemantics(retry).value, 'Refreshing');
      }
      await tester.tap(retry);
      await tester.tap(close);
      await tester.pump();
      expect(retries, 1);
      expect(find.text('Could not refresh'), findsOneWidget);
    }
    expect(dismissals, 2);
    await render(const ModelInteractiveState(isVisible: false));
    expect(retry, findsNothing);
    expect(close, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(dismissals, 3);
  });

  testWidgets(
    'long labels wrap at double scale with both palettes and material defaults',
    (WidgetTester tester) async {
      for (final Brightness brightness in Brightness.values) {
        for (final ThemeData theme in <ThemeData>[
          ThemeData(brightness: brightness),
          defaultModelDesignSystem().toThemeData(brightness: brightness),
        ]) {
          await _render(
            tester,
            DsBannerWidget(
              title: 'Unable to update your changes',
              icon: Icons.warning,
              intent: ModelInteractiveSemantic.warning,
              message: 'You can keep editing while the connection is restored.',
              actionLabel: 'Try sending the changes again',
              onAction: () {},
              onDismiss: () {},
            ),
            theme: theme,
            scale: 2,
          );
          expect(tester.takeException(), isNull);
          expect(find.bySemanticsLabel('Close'), findsOneWidget);
          for (final Finder target in <Finder>[
            find.byType(DsPrimaryButtonWidget),
            find.byType(DsIconButtonWidget),
          ]) {
            await tester.ensureVisible(target);
            expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
            expect(tester.getSize(target).width, greaterThanOrEqualTo(48));
          }
        }
      }
    },
  );
}

Future<void> _render(
  WidgetTester tester,
  DsBannerWidget banner, {
  ThemeData? theme,
  double scale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: theme,
    home: Scaffold(
      body: SizedBox(
        width: 280,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: SingleChildScrollView(child: banner),
        ),
      ),
    ),
  ),
);
