import 'dart:async';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

enum _Choice { stay, pay, leave, signIn, signOut }

const DsDialogAction<_Choice> _stay = DsDialogAction<_Choice>(
  label: 'Continue',
  value: _Choice.stay,
);
const DsDialogAction<_Choice> _pay = DsDialogAction<_Choice>(
  label: 'Pay',
  value: _Choice.pay,
);
const DsDialogAction<_Choice> _cancel = DsDialogAction<_Choice>(
  label: 'Cancel',
  value: _Choice.stay,
);
const DsDialogAction<_Choice> _leave = DsDialogAction<_Choice>(
  label: 'Leave',
  value: _Choice.leave,
  intent: ModelInteractiveSemantic.danger,
);
const DsDialogAction<_Choice> _login = DsDialogAction<_Choice>(
  label: 'Sign in',
  value: _Choice.signIn,
);
const DsDialogAction<_Choice> _logout = DsDialogAction<_Choice>(
  label: 'Sign out',
  value: _Choice.signOut,
);

final DsDialogSpec<_Choice> _report = DsDialogSpec<_Choice>.acknowledgement(
  title: 'Report ready',
  acknowledgement: _stay,
);
final DsDialogSpec<_Choice> _payment = DsDialogSpec<_Choice>.acknowledgement(
  title: 'Link ready',
  acknowledgement: _stay,
  action: _pay,
  intent: ModelInteractiveSemantic.success,
  icon: Icons.check,
);
final DsDialogSpec<_Choice> _edits = DsDialogSpec<_Choice>.decision(
  title: 'Unsaved changes',
  primary: _leave,
  secondary: _cancel,
  backBehavior: DsDialogBackBehavior.secondary,
  intent: ModelInteractiveSemantic.warning,
);
final DsDialogSpec<_Choice> _expired = DsDialogSpec<_Choice>.decision(
  title: 'Session expired',
  intent: ModelInteractiveSemantic.danger,
  icon: Icons.lock_outline,
  primary: _login,
);
final DsDialogSpec<_Choice> _twoExits = DsDialogSpec<_Choice>.decision(
  title: 'Choose a destination',
  primary: _login,
  secondary: _logout,
);

void main() {
  test('spec normalizes emphasis and distinguishes a safe back action', () {
    expect(_report.primary, same(_stay));
    expect(_report.secondary, isNull);
    expect(_report.intent, ModelInteractiveSemantic.neutral);
    expect(_payment.primary, same(_pay));
    expect(_payment.secondary, same(_stay));
    expect(_payment.backAction, same(_stay));
    expect(_edits.backAction, same(_cancel));
    expect(_expired.backAction, isNull);
    expect(_twoExits.backAction, isNull);
  });

  test('invalid specs fail without relying on asserts', () {
    const DsDialogAction<_Choice> blank = DsDialogAction<_Choice>(
      label: ' ',
      value: _Choice.leave,
    );
    expect(
      () => DsDialogSpec<_Choice>.decision(title: ' ', primary: _login),
      throwsArgumentError,
    );
    expect(
      () => DsDialogSpec<_Choice>.decision(title: 'Title', primary: blank),
      throwsArgumentError,
    );
    expect(
      () => DsDialogSpec<_Choice>.acknowledgement(
        title: 'Title',
        acknowledgement: blank,
        action: _pay,
      ),
      throwsArgumentError,
    );
    expect(
      () => DsDialogSpec<_Choice>.decision(
        title: 'Title',
        primary: _stay,
        secondary: _cancel,
      ),
      throwsArgumentError,
    );
    expect(
      () => DsDialogSpec<_Choice>.decision(
        title: 'Title',
        primary: _leave,
        backBehavior: DsDialogBackBehavior.secondary,
      ),
      throwsArgumentError,
    );
  });

  test('acknowledgement rejects a destructive Escape or back action', () {
    expect(
      () => DsDialogSpec<_Choice>.acknowledgement(
        title: 'Unsaved changes',
        acknowledgement: _leave,
      ),
      throwsArgumentError,
    );
    expect(
      () => DsDialogSpec<_Choice>.acknowledgement(
        title: 'Unsaved changes',
        acknowledgement: _leave,
        action: _stay,
      ),
      throwsArgumentError,
    );
  });

  test('decision rejects a destructive secondary Escape or back action', () {
    expect(
      () => DsDialogSpec<_Choice>.decision(
        title: 'Unsaved changes',
        primary: _stay,
        secondary: _leave,
        backBehavior: DsDialogBackBehavior.secondary,
      ),
      throwsArgumentError,
    );
  });

  for (final DsDialogSpec<_Choice> spec in <DsDialogSpec<_Choice>>[
    _report,
    _payment,
    _edits,
    _expired,
    DsDialogSpec<_Choice>.acknowledgement(
      title: 'Review changes',
      acknowledgement: _stay,
      action: _leave,
    ),
    DsDialogSpec<_Choice>.decision(
      title: 'Choose whether to leave',
      primary: _stay,
      secondary: _leave,
    ),
    _twoExits,
  ]) {
    testWidgets(
      '${spec.title} handles barrier, Escape, local back and explicit choices',
      (WidgetTester tester) async {
        final BuildContext context = await _page(tester);
        for (final bool keyboard in <bool>[true, false]) {
          final Future<_Choice?> result = showDsDialog<_Choice>(
            context: context,
            spec: spec,
          );
          await tester.pumpAndSettle();
          await tester.tapAt(const Offset(8, 8));
          await tester.pumpAndSettle();
          expect(find.text(spec.title), findsOneWidget);
          expect(find.semantics.byLabel('Background'), findsNothing);
          expect(find.semantics.byLabel(spec.title), findsOne);
          if (keyboard) {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          } else {
            await tester.binding.handlePopRoute();
          }
          await tester.pumpAndSettle();
          if (spec.backAction == null) {
            expect(find.text(spec.title), findsOneWidget);
            await tester.tap(find.text(spec.primary.label));
            await tester.pumpAndSettle();
          }
          expect(await result, (spec.backAction ?? spec.primary).value);
          expect(find.text('Background'), findsOneWidget);
        }

        for (final DsDialogAction<_Choice> action in <DsDialogAction<_Choice>>[
          spec.primary,
          ?spec.secondary,
        ]) {
          final Future<_Choice?> result = showDsDialog<_Choice>(
            context: context,
            spec: spec,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(action.label));
          await tester.pumpAndSettle();
          expect(await result, action.value);
        }
      },
    );
  }

  testWidgets(
    'safe focus, closed Tab loop and unchanged editing state on return',
    (WidgetTester tester) async {
      final TextEditingController controller = TextEditingController(
        text: 'Draft',
      )..selection = const TextSelection.collapsed(offset: 2);
      final FocusNode field = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(field.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              controller: controller,
              focusNode: field,
              selectAllOnFocus: false,
            ),
          ),
        ),
      );
      field.requestFocus();
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(find.byType(TextField));
      for (final DsDialogSpec<_Choice> spec in <DsDialogSpec<_Choice>>[
        _payment,
        _edits,
      ]) {
        final Future<_Choice?> result = showDsDialog<_Choice>(
          context: context,
          spec: spec,
        );
        await tester.pumpAndSettle();
        final Finder safe = find.bySemanticsLabel(spec.secondary!.label);
        expect(
          tester.getSemantics(safe).flagsCollection.isFocused,
          Tristate.isTrue,
        );
        for (final String label in <String>[
          spec.primary.label,
          spec.secondary!.label,
        ]) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(
            tester
                .getSemantics(find.bySemanticsLabel(label))
                .flagsCollection
                .isFocused,
            Tristate.isTrue,
          );
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(await result, _Choice.stay);
        expect(field.hasFocus, isTrue);
        expect(controller.text, 'Draft');
        expect(controller.selection.baseOffset, 2);
      }
    },
  );

  testWidgets(
    'a mandatory decision starts on content, never on a destination',
    (WidgetTester tester) async {
      final BuildContext context = await _page(tester);
      final Future<_Choice?> result = showDsDialog<_Choice>(
        context: context,
        spec: _twoExits,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(_twoExits.title), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await result, _Choice.signOut);
    },
  );

  testWidgets(
    'first selection wins across same-frame taps, semantics and late failures',
    (WidgetTester tester) async {
      final BuildContext context = await _page(tester);
      final Completer<void> payment = Completer<void>();
      int attempts = 0;
      Future<void> pay() async {
        final _Choice? result = await showDsDialog<_Choice>(
          context: context,
          spec: _payment,
        );
        if (result == _Choice.pay) {
          attempts++;
          await payment.future;
        }
      }

      final Future<void> completion = expectLater(pay(), throwsStateError);
      await tester.pumpAndSettle();
      final SemanticsNode cancel = tester.getSemantics(
        find.bySemanticsLabel('Continue'),
      );
      final Offset payTarget = tester.getCenter(find.text('Pay'));
      final Offset continueTarget = tester.getCenter(find.text('Continue'));
      await tester.tapAt(payTarget);
      await tester.tapAt(payTarget);
      await tester.tapAt(continueTarget);
      cancel.owner!.performAction(cancel.id, SemanticsAction.tap);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(attempts, 1);
      final Future<_Choice?> next = showDsDialog<_Choice>(
        context: context,
        spec: _expired,
      );
      await tester.pumpAndSettle();
      payment.completeError(StateError('offline'));
      await completion;
      await tester.pumpAndSettle();
      expect(find.text('Session expired'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(await next, _Choice.signIn);
    },
  );

  testWidgets('JocaaguraApp with a policy gives the modal priority on back', (
    WidgetTester tester,
  ) async {
    final PageRegistry registry = PageRegistry(<String, PageWidgetBuilder>{
      for (final String name in <String>['home', 'editor'])
        name: (_, PageModel page) => Scaffold(body: Text(page.name)),
    });
    final AppManager app = AppManager(AppConfig.dev(registry: registry));
    addTearDown(app.dispose);
    app.pageManager.setStack(
      NavStackModel(const <PageModel>[
        PageModel(name: 'home', segments: <String>['home']),
        PageModel(name: 'editor', segments: <String>['editor']),
      ]),
    );
    int requests = 0;
    await tester.pumpWidget(
      JocaaguraApp(
        appManager: app,
        registry: registry,
        initialLocation: '/editor',
        userBackNavigationPolicy: (_) async {
          requests++;
          final _Choice? choice = await showDsDialog<_Choice>(
            context: tester.element(find.text('editor')),
            spec: _edits,
          );
          return choice == _Choice.leave;
        },
      ),
    );
    await tester.pumpAndSettle();
    final BuildContext context = tester.element(find.text('editor'));
    final MyAppRouterDelegate router =
        Router.of(context).routerDelegate as MyAppRouterDelegate;
    final Future<_Choice?> mandatory = showDsDialog<_Choice>(
      context: context,
      spec: _expired,
    );
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(requests, 0);
    expect(find.text('Session expired'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(await mandatory, _Choice.signIn);

    final Future<bool> pending = router.requestUserBack();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(await pending, isTrue);
    expect(requests, 1);
    expect(app.pageManager.historyNames, <String>['home', 'editor']);

    final Future<bool> approved = router.requestUserBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(await approved, isTrue);
    expect(requests, 2);
    expect(app.pageManager.historyNames, <String>['home']);
  });

  testWidgets('external pop cannot authorize a destructive operation', (
    WidgetTester tester,
  ) async {
    final BuildContext context = await _page(tester);
    final Future<_Choice?> decision = showDsDialog<_Choice>(
      context: context,
      spec: _edits,
    );
    await tester.pumpAndSettle();
    Navigator.of(context).pop<_Choice>(_Choice.leave);
    await tester.pumpAndSettle();
    expect(await decision, isNull);
    expect(find.text('Background'), findsOneWidget);
  });

  testWidgets('an acknowledgement focuses the sole safe action', (
    WidgetTester tester,
  ) async {
    final BuildContext context = await _page(tester);
    final Future<_Choice?> result = showDsDialog<_Choice>(
      context: context,
      spec: _report,
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(await result, _Choice.stay);
  });

  testWidgets('danger header and destructive fill are independent', (
    WidgetTester tester,
  ) async {
    for (final Brightness brightness in Brightness.values) {
      final ThemeData theme = defaultModelDesignSystem().toThemeData(
        brightness: brightness,
      );
      final ColorScheme colors = theme.colorScheme;
      for (final DsDialogSpec<_Choice> spec in <DsDialogSpec<_Choice>>[
        _edits,
        _expired,
        DsDialogSpec<_Choice>.decision(
          title: 'Discard draft?',
          intent: ModelInteractiveSemantic.danger,
          primary: _leave,
          secondary: _cancel,
          backBehavior: DsDialogBackBehavior.secondary,
        ),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            themeAnimationDuration: Duration.zero,
            home: Scaffold(
              body: DsDialogWidget<_Choice>(spec: spec, onSelected: (_) {}),
            ),
          ),
        );
        final bool destructive = spec.primary == _leave;
        final Finder surface = find.descendant(
          of: find.byType(DsPrimaryButtonWidget),
          matching: find.byType(DecoratedBox),
        );
        expect(
          (tester.widget<DecoratedBox>(surface).decoration as ShapeDecoration)
              .color,
          destructive ? colors.error : colors.primaryContainer,
        );
        expect(
          tester.widget<Text>(find.text(spec.primary.label)).style?.color,
          destructive ? colors.onError : colors.onPrimaryContainer,
        );
        if (spec.intent == ModelInteractiveSemantic.danger) {
          expect(
            find.byIcon(spec.icon ?? Icons.error_outline_rounded),
            findsOneWidget,
          );
          expect(
            tester.widget<Text>(find.text(spec.title)).style?.color,
            colors.onErrorContainer,
          );
          final Finder header = find.ancestor(
            of: find.text(spec.title),
            matching: find.byType(DecoratedBox),
          );
          expect(
            (tester.widget<DecoratedBox>(header.first).decoration
                    as ShapeDecoration)
                .color,
            colors.errorContainer,
          );
        } else {
          expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
        }
      }
    }
  });

  testWidgets('external pop and navigator disposal resolve without a choice', (
    WidgetTester tester,
  ) async {
    final BuildContext context = await _page(tester);
    final Future<_Choice?> first = showDsDialog<_Choice>(
      context: context,
      spec: _expired,
    );
    await tester.pumpAndSettle();
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(await first, isNull);
    final Future<_Choice?> second = showDsDialog<_Choice>(
      context: context,
      spec: _edits,
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    expect(await second, isNull);
  });

  testWidgets('a custom presenter receives values without popping its page', (
    WidgetTester tester,
  ) async {
    _Choice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DsDialogWidget<_Choice>(
            spec: _edits,
            onSelected: (_Choice value) => choice = value,
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<DsPrimaryButtonWidget>(find.byType(DsPrimaryButtonWidget))
          .state
          .semantic,
      ModelInteractiveSemantic.danger,
    );
    await tester.tap(find.text('Leave'));
    await tester.pump();
    expect(choice, _Choice.leave);
    expect(find.text(_edits.title), findsOneWidget);
  });

  testWidgets(
    'long text and both targets remain reachable in a short viewport',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 300);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final Brightness brightness in Brightness.values) {
        final BuildContext context = await _page(
          tester,
          theme: brightness == Brightness.dark
              ? defaultModelDesignSystem().toThemeData(brightness: brightness)
              : ThemeData.light(),
          scale: 2,
        );
        final Future<_Choice?> result = showDsDialog<_Choice>(
          context: context,
          spec: DsDialogSpec<_Choice>.decision(
            title: 'You have unsaved changes in your profile',
            intent: ModelInteractiveSemantic.danger,
            message: 'Review the consequences before leaving. ' * 8,
            primary: const DsDialogAction<_Choice>(
              label: 'Discard all my changes',
              value: _Choice.leave,
            ),
            secondary: _cancel,
            backBehavior: DsDialogBackBehavior.secondary,
          ),
        );
        await tester.pumpAndSettle();
        for (final String label in <String>[
          'Cancel',
          'Discard all my changes',
        ]) {
          final Finder button = find.bySemanticsLabel(label);
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          expect(button.hitTestable(), findsOneWidget);
        }
        await tester.tap(find.text('Discard all my changes'));
        await tester.pumpAndSettle();
        expect(await result, _Choice.leave);
        expect(tester.takeException(), isNull);
      }
    },
  );
}

Future<BuildContext> _page(
  WidgetTester tester, {
  ThemeData? theme,
  double scale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: const Scaffold(body: Text('Background')),
      ),
    ),
  );
  return tester.element(find.text('Background'));
}
