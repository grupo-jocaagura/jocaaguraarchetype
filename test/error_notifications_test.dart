import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

ErrorItem event(String code, [ErrorLevelEnum level = ErrorLevelEnum.warning]) =>
    ErrorItem(
      title: code,
      code: code,
      description: 'private',
      errorLevel: level,
    );
final ErrorItem danger = event('critical', ErrorLevelEnum.danger);
final ErrorItem severe = event('notice', ErrorLevelEnum.severe);

ErrorPresentation decision(
  String text, {
  FutureOr<void> Function(bool)? action,
  bool cancel = false,
}) => ErrorPresentation.dialog<bool>(
  spec: DsDialogSpec<bool>.decision(
    title: text,
    primary: const DsDialogAction<bool>(label: 'Open', value: true),
    secondary: cancel
        ? const DsDialogAction<bool>(label: 'Cancel', value: false)
        : null,
    backBehavior: cancel
        ? DsDialogBackBehavior.secondary
        : DsDialogBackBehavior.blocked,
  ),
  onSelected: action ?? (bool _) {},
);

ErrorPresentation fallback(ErrorItem error) => decision(error.title);

Future<BlocUserNotifications> mount(
  WidgetTester t, {
  ErrorNotificationConfig? config,
  Widget? child,
  BlocUserNotifications? bloc,
}) async {
  final BlocUserNotifications b = bloc ?? BlocUserNotifications();
  final BlocResponsive r = BlocResponsive();
  addTearDown(r.dispose);
  addTearDown(b.dispose);
  await t.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (BuildContext context) {
          r.setSizeFromContext(context);
          return ErrorNotificationHost(
            notifications: b,
            responsive: r,
            config: config ?? ErrorNotificationConfig(dangerFallback: fallback),
            child: child ?? const Scaffold(body: Text('page')),
          );
        },
      ),
    ),
  );
  await t.pumpAndSettle();
  return b;
}

class _WithDs extends AppManager {
  _WithDs(super.config);
  final BlocDesignSystem design = BlocDesignSystem(defaultModelDesignSystem());
  @override
  T requireModuleOfType<T extends BlocModule>() {
    if (T == BlocDesignSystem) {
      return design as T;
    }
    return super.requireModuleOfType<T>();
  }
}

class _Session implements BlocSession {
  final StreamController<SessionState> events =
      StreamController<SessionState>.broadcast();
  @override
  Stream<SessionState> get stream => events.stream;
  @override
  SessionState get stateOrDefault => const Authenticated(defaultUserModel);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('review 205', () {
    for (final String boundary in <String>['session', 'scope', 'remount']) {
      testWidgets('managed recovery becomes stale after $boundary', (
        WidgetTester t,
      ) async {
        final BlocUserNotifications b = await mount(t);
        final ErrorNotificationScope? scope = boundary == 'scope'
            ? b.createErrorScope()
            : null;
        final Completer<void> resume = Completer<void>();
        final List<ErrorAdmission> results = <ErrorAdmission>[];
        bool started = false;
        b.showError(
          danger,
          scope: scope,
          presentation: decision(
            'A',
            action: (_) async {
              started = true;
              await resume.future;
              results.add(b.showError(severe));
              results.add(
                b.showError(event('other'), scope: b.createErrorScope()),
              );
              results.add(
                b.showError(event('diagnostic', ErrorLevelEnum.systemInfo)),
              );
            },
          ),
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Open'));
        await t.pumpAndSettle();
        expect(started, isTrue);
        switch (boundary) {
          case 'session':
            b.resetErrors();
          case 'scope':
            b.invalidateScope(scope!);
          case 'remount':
            await t.pumpWidget(const SizedBox());
            await mount(t, bloc: b);
        }
        resume.complete();
        await t.pumpAndSettle();
        expect(results, List<ErrorAdmission>.filled(3, ErrorAdmission.stale));
        expect(b.errorCount, 0);
        expect(b.showError(severe), ErrorAdmission.accepted);
        await t.pumpAndSettle();
        expect(find.text('notice'), findsOneWidget);
      });
    }

    testWidgets(
      'derived banner retry inherits its original context and cycle identity',
      (WidgetTester t) async {
        final BlocUserNotifications b = await mount(t);
        final ErrorNotificationScope scope = b.createErrorScope();
        final List<ErrorAdmission> results = <ErrorAdmission>[];
        b.showError(
          event('network'),
          scope: scope,
          deduplicationKey: 'offline',
          presentation: ErrorPresentation.banner(
            title: 'Offline',
            actionLabel: 'Retry',
            onAction: () async {
              await Future<void>.value();
              results.add(
                b.showError(event('network'), presentation: decision('loop')),
              );
              results.add(b.showError(severe));
            },
          ),
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Retry'));
        await t.pumpAndSettle();
        expect(results, <ErrorAdmission>[
          ErrorAdmission.recoveryCycle,
          ErrorAdmission.accepted,
        ]);
        expect(find.text('notice'), findsOneWidget);
        b.invalidateScope(scope);
        await t.pumpAndSettle();
        expect(b.errorCount, 0);
      },
    );

    testWidgets(
      'origin invalidation wins during policy and before derived delivery',
      (WidgetTester t) async {
        late BlocUserNotifications b;
        late ErrorNotificationScope origin;
        final List<ErrorAdmission> results = <ErrorAdmission>[];
        int calls = 0;
        b = await mount(
          t,
          config: ErrorNotificationConfig(
            dangerFallback: fallback,
            policy: (ErrorItem item) {
              if (item.code == 'invalidate') {
                b.invalidateScope(origin);
              }
              return null;
            },
          ),
        );
        final ErrorNotificationScope other = b.createErrorScope();
        for (final String step in <String>['policy', 'resident', 'delivery']) {
          origin = b.createErrorScope();
          b.showError(
            danger,
            scope: origin,
            presentation: decision(
              'Origin',
              action: (_) {
                results.add(
                  step == 'policy'
                      ? b.showError(event('invalidate'), scope: other)
                      : b.showError(
                          severe,
                          scope: other,
                          presentation: decision(
                            'Derived',
                            action: (_) => calls++,
                          ),
                        ),
                );
              },
            ),
          );
          await t.pumpAndSettle();
          await t.tap(find.text('Open'));
          await t.pumpAndSettle();
          if (step != 'policy') {
            expect(find.text('Derived'), findsOneWidget);
            if (step == 'delivery') {
              await t.tap(find.text('Open'));
            }
            b.invalidateScope(origin);
            await t.pumpAndSettle();
          }
          expect(b.errorCount, 0);
        }
        expect(results, <ErrorAdmission>[
          ErrorAdmission.stale,
          ErrorAdmission.accepted,
          ErrorAdmission.accepted,
        ]);
        expect(calls, 0);
        expect(b.showError(severe, scope: other), ErrorAdmission.accepted);
      },
    );

    ErrorPresentation recovery({bool two = false, bool safe = false}) =>
        ErrorPresentation.dialog<bool>(
          spec: DsDialogSpec<bool>.decision(
            title: 'Recovery',
            intent: ModelInteractiveSemantic.danger,
            primary: const DsDialogAction<bool>(
              label: 'Delete',
              value: true,
              intent: ModelInteractiveSemantic.danger,
            ),
            secondary: two
                ? DsDialogAction<bool>(
                    label: 'Alternative',
                    value: false,
                    intent: safe
                        ? ModelInteractiveSemantic.secondary
                        : ModelInteractiveSemantic.danger,
                  )
                : null,
          ),
          onSelected: (_) {},
        );

    for (final bool two in <bool>[false, true]) {
      testWidgets('destructive-only danger falls back once (two=$two)', (
        WidgetTester t,
      ) async {
        int count = 0;
        final BlocUserNotifications b = await mount(
          t,
          config: ErrorNotificationConfig(
            policy: (_) => recovery(two: two),
            dangerFallback: (_) {
              count++;
              return decision('Safe fallback');
            },
          ),
        );
        expect(
          b.showError(danger, presentation: two ? recovery(two: true) : null),
          ErrorAdmission.accepted,
        );
        await t.pumpAndSettle();
        expect(count, 1);
        expect(find.text('Safe fallback'), findsOneWidget);
        expect(find.text('Delete'), findsNothing);
      });

      testWidgets(
        'destructive-only fallback has no authorized exit (two=$two)',
        (WidgetTester t) async {
          int count = 0;
          final BlocUserNotifications b = await mount(
            t,
            config: ErrorNotificationConfig(
              dangerFallback: (_) {
                count++;
                return recovery(two: two);
              },
            ),
          );
          expect(b.showError(danger), ErrorAdmission.invalidPresentation);
          expect(t.takeException(), isStateError);
          expect(count, 1);
          expect(b.errorCount, 0);
          await t.pumpAndSettle();
          expect(find.byType(Dialog), findsNothing);
        },
      );
    }

    testWidgets(
      'one safe secondary suffices for explicit and fallback danger',
      (WidgetTester t) async {
        int count = 0;
        final ErrorPresentation mixed = recovery(two: true, safe: true);
        final BlocUserNotifications b = await mount(
          t,
          config: ErrorNotificationConfig(
            dangerFallback: (_) {
              count++;
              return mixed;
            },
          ),
        );
        for (final ErrorPresentation? choice in <ErrorPresentation?>[
          mixed,
          null,
        ]) {
          expect(
            b.showError(danger, presentation: choice),
            ErrorAdmission.accepted,
          );
          await t.pumpAndSettle();
          expect(find.text('Delete'), findsOneWidget);
          expect(find.text('Alternative'), findsOneWidget);
          await t.tap(find.text('Alternative'));
          await t.pumpAndSettle();
        }
        expect(count, 1);
      },
    );

    testWidgets('structural settings stay fixed until remount', (
      WidgetTester t,
    ) async {
      Duration original = Duration.zero;
      Duration next = const Duration(hours: 1);
      final ErrorNotificationConfig initial = ErrorNotificationConfig(
        dangerFallback: fallback,
        capacity: 4,
        dangerReserve: 1,
        elapsed: () => original,
      );
      final ErrorNotificationConfig updated = ErrorNotificationConfig(
        dangerFallback: (_) => decision('Updated'),
        capacity: 3,
        elapsed: () => next,
        toastDuration: const Duration(seconds: 2),
      );
      final BlocUserNotifications b = await mount(t, config: initial);
      b.showError(severe, validFor: const Duration(seconds: 5));
      await t.pumpAndSettle();
      await mount(t, bloc: b, config: updated);
      expect(b.errorCount, 1);
      expect(b.showError(severe), ErrorAdmission.accepted);
      expect(b.showError(severe), ErrorAdmission.accepted);
      expect(b.showError(severe), ErrorAdmission.queueFull);
      expect(b.showError(danger), ErrorAdmission.accepted);
      expect(b.showError(danger), ErrorAdmission.queueFull);
      await t.pumpAndSettle();
      expect(find.text('Updated'), findsOneWidget);
      original = const Duration(seconds: 5);
      await t.pump(original);
      expect(b.errorCount, 3);
      b.resetErrors();
      expect(b.showError(event('toast')), ErrorAdmission.accepted);
      original += const Duration(seconds: 2);
      await t.pump(const Duration(seconds: 2));
      expect(b.errorCount, 0);
      await t.pumpWidget(const SizedBox());
      await mount(t, bloc: b, config: updated);
      b.showError(severe, validFor: const Duration(seconds: 3));
      expect(b.showError(severe), ErrorAdmission.queueFull);
      expect(b.showError(danger), ErrorAdmission.accepted);
      expect(b.showError(danger), ErrorAdmission.accepted);
      expect(b.showError(danger), ErrorAdmission.queueFull);
      next += const Duration(seconds: 3);
      await t.pump(const Duration(seconds: 3));
      expect(b.errorCount, 2);
      b.resetErrors();
    });
  });

  testWidgets(
    'DS rebuild, rotation and manager replacement preserve only valid choices',
    (WidgetTester t) async {
      final PageRegistry registry = PageRegistry(<String, PageWidgetBuilder>{
        'home': (_, __) => const Scaffold(body: Text('Home')),
      });
      final _WithDs manager = _WithDs(AppConfig.dev(registry: registry));
      addTearDown(manager.dispose);
      addTearDown(manager.design.dispose);
      final ErrorNotificationConfig config = ErrorNotificationConfig(
        dangerFallback: fallback,
      );
      await t.pumpWidget(
        JocaaguraApp(
          appManager: manager,
          registry: registry,
          errorNotifications: config,
        ),
      );
      await t.pumpAndSettle();
      final BlocUserNotifications b = manager.notifications;
      final ErrorNotificationScope scope = b.createErrorScope();
      b.showError(danger, scope: scope);
      await t.pumpAndSettle();
      final Element dialog = t.element(find.byType(Dialog));
      manager.design.setNewDs(defaultModelDesignSystem());
      await t.binding.setSurfaceSize(const Size(350, 680));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpAndSettle();
      expect(t.element(find.byType(Dialog)), same(dialog));
      final JocaaguraApp other = JocaaguraApp.dev(
        registry: registry,
        projectorMode: false,
        errorNotifications: config,
      );
      await t.pumpWidget(other);
      await t.pumpAndSettle();
      addTearDown(other.appManager.dispose);
      expect(find.byType(ErrorNotificationHost), findsOneWidget);
      expect(b.showError(danger), ErrorAdmission.unavailable);
      expect(
        other.appManager.notifications.showError(severe, scope: scope),
        ErrorAdmission.stale,
      );
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets(
    'simultaneous choices and back cannot authorize the next dialog',
    (WidgetTester t) async {
      final BlocUserNotifications b = await mount(t);
      final List<bool> calls = <bool>[];
      b.showError(
        event('a'),
        presentation: decision('A', cancel: true, action: calls.add),
      );
      b.showError(
        event('b'),
        presentation: decision('B', cancel: true, action: calls.add),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Open'));
      await t.tap(find.text('Cancel'));
      expect(b.handleErrorBack(), isTrue);
      await t.pumpAndSettle();
      expect(calls, <bool>[true]);
      expect(find.text('B'), findsOneWidget);
      expect(b.handleErrorBack(), isTrue);
      await t.pumpAndSettle();
      expect(calls, <bool>[true, false]);
    },
  );

  for (final bool invalidate in <bool>[false, true]) {
    testWidgets('link, A/A/B and late failure of A (invalidate=$invalidate)', (
      WidgetTester t,
    ) async {
      final List<String> diagnostics = <String>[];
      final BlocUserNotifications b = await mount(
        t,
        config: ErrorNotificationConfig(
          dangerFallback: fallback,
          onDiagnostic: invalidate
              ? (ErrorItem e) => diagnostics.add(e.code)
              : null,
        ),
      );
      final ErrorNotificationScope scope = b.createErrorScope();
      final Completer<void> query = Completer<void>();
      final List<String> calls = <String>[];
      b.showError(severe, scope: scope);
      await t.pumpAndSettle();
      expect(find.text('notice'), findsOneWidget);
      ErrorAdmission payment(String id) => b.showError(
        danger,
        operationId: id,
        scope: scope,
        presentation: decision(
          id,
          action: (_) async {
            calls.add(id);
            if (id == 'A') {
              await query.future;
            }
          },
        ),
      );
      expect(payment('A'), ErrorAdmission.accepted);
      expect(payment('A'), ErrorAdmission.duplicate);
      expect(payment('B'), ErrorAdmission.accepted);
      await t.pumpAndSettle();
      await t.tap(find.text('Open'));
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(find.text('B'), findsOneWidget);
      final StateError lateError = StateError('failed A');
      query.completeError(lateError);
      await t.pumpAndSettle();
      if (invalidate) {
        expect(diagnostics, <String>['notifications.recoveryFailed']);
      } else {
        expect(t.takeException(), same(lateError));
      }
      expect(t.takeException(), isNull);
      expect(find.text('B'), findsOneWidget);
      expect(calls, <String>['A']);
      if (invalidate) {
        b.invalidateScope(scope);
      } else {
        await t.tap(find.text('Open'));
      }
      await t.pumpAndSettle();
      expect(calls, invalidate ? <String>['A'] : <String>['A', 'B']);
      expect(find.text('notice'), invalidate ? findsNothing : findsOneWidget);
      expect(b.errorCount, invalidate ? 0 : 1);
    });
  }

  testWidgets(
    'session wrapper retains refresh and clears all layers at logout',
    (WidgetTester t) async {
      const PageModel home = PageModel(
        name: 'home',
        segments: <String>['home'],
      );
      final PageRegistry registry = PageRegistry(<String, PageWidgetBuilder>{
        'home': (_, __) => const Scaffold(body: Text('home')),
      });
      final AppManager app = AppManager(AppConfig.dev(registry: registry));
      final _Session session = _Session();
      addTearDown(session.events.close);
      await t.pumpWidget(
        JocaaguraAppWithSession.dev(
          registry: registry,
          appManager: app,
          sessionBloc: session,
          sessionPages: const SessionPages(
            splash: home,
            homePublic: home,
            login: home,
            homeAuthenticated: home,
            sessionClosed: home,
            authenticating: home,
            sessionError: home,
          ),
          configureMenusForLoggedIn: (_) {},
          configureMenusForLoggedOut: (_) {},
          errorNotifications: ErrorNotificationConfig(dangerFallback: fallback),
        ),
      );
      await t.pumpAndSettle();
      final BlocUserNotifications b = app.notifications;
      final ErrorNotificationScope original = b.createErrorScope();
      int calls = 0;
      b.showError(
        event('net'),
        deduplicationKey: 'net',
        presentation: ErrorPresentation.banner(title: 'Offline'),
      );
      b.showError(severe);
      for (final String id in <String>['A', 'B']) {
        b.showError(
          danger,
          operationId: id,
          presentation: decision(id, action: (_) => calls++),
        );
      }
      session.events.add(const Refreshing(Authenticated(defaultUserModel)));
      await t.pumpAndSettle();
      expect(b.errorCount, 4);
      expect(find.text('A'), findsOneWidget);
      session.events.add(const Unauthenticated());
      await t.pumpAndSettle();
      expect(b.errorCount, 0);
      session.events.add(const Authenticated(defaultUserModel));
      await t.pumpAndSettle();
      expect(b.showError(danger, scope: original), ErrorAdmission.stale);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(DsBannerWidget), findsNothing);
      expect(calls, 0);
      await t.pumpWidget(const SizedBox());
      expect(session.events.hasListener, isFalse);
    },
  );

  testWidgets(
    'banner leaves form editable and modal restores focus on Escape',
    (WidgetTester t) async {
      final FocusNode node = FocusNode();
      addTearDown(node.dispose);
      final BlocUserNotifications b = await mount(
        t,
        child: Scaffold(body: TextField(focusNode: node)),
      );
      b.showError(
        event('net'),
        deduplicationKey: 'net',
        presentation: ErrorPresentation.banner(title: 'Offline'),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Editing');
      expect(node.hasFocus, isTrue);
      b.showError(severe);
      await t.pumpAndSettle();
      expect(node.hasFocus, isFalse);
      final DsDialogWidget<Object> modal = t.widget<DsDialogWidget<Object>>(
        find.byType(DsDialogWidget<Object>),
      );
      expect(modal.safeActionFocusNode!.hasFocus, isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(node.hasFocus, isTrue);
      expect(find.text('Editing'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
    },
  );

  testWidgets(
    'throwing policy defaults safely and resume revalidates the deadline',
    (WidgetTester t) async {
      Duration now = Duration.zero;
      final BlocUserNotifications b = await mount(
        t,
        config: ErrorNotificationConfig(
          dangerFallback: fallback,
          elapsed: () => now,
          policy: (_) => throw StateError('policy'),
        ),
      );
      expect(
        b.showError(severe, validFor: const Duration(seconds: 1)),
        ErrorAdmission.accepted,
      );
      expect(t.takeException(), isStateError);
      await t.pumpAndSettle();
      expect(find.text('notice'), findsOneWidget);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now = const Duration(seconds: 1);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(b.errorCount, 0);
      expect(find.byType(Dialog), findsNothing);
    },
  );

  test('unmounted and invalid configurations', () {
    final BlocUserNotifications b = BlocUserNotifications();
    addTearDown(b.dispose);
    expect(b.showError(danger), ErrorAdmission.unavailable);
    expect(
      () => ErrorNotificationConfig(dangerFallback: fallback, capacity: 2),
      throwsArgumentError,
    );
    expect(
      () => ErrorNotificationConfig(dangerFallback: fallback, dangerReserve: 0),
      throwsArgumentError,
    );
    expect(
      () => ErrorNotificationConfig(
        dangerFallback: fallback,
        toastDuration: Duration.zero,
      ),
      throwsArgumentError,
    );
  });

  testWidgets(
    'diagnostics bypass UI and policy, explicit overrides and fallback once',
    (WidgetTester t) async {
      int policies = 0;
      int backups = 0;
      final List<String> diagnostics = <String>[];
      late BlocUserNotifications b;
      b = await mount(
        t,
        config: ErrorNotificationConfig(
          policy: (ErrorItem e) {
            policies++;
            return ErrorPresentation.toast('policy');
          },
          dangerFallback: (ErrorItem e) {
            backups++;
            expect(b.showError(e), ErrorAdmission.recoveryCycle);
            return fallback(e);
          },
          onDiagnostic: (ErrorItem e) {
            diagnostics.add(e.code);
            expect(b.showError(e), ErrorAdmission.recoveryCycle);
          },
        ),
      );
      final Map<String, dynamic> before = danger.toJson();
      expect(
        b.showError(
          event('cache', ErrorLevelEnum.systemInfo),
          presentation: decision('bad'),
        ),
        ErrorAdmission.diagnosticOnly,
      );
      expect(diagnostics, <String>['cache']);
      expect(b.errorCount, 0);
      expect(
        b.showError(
          event('one'),
          presentation: ErrorPresentation.toast('explicit'),
        ),
        ErrorAdmission.accepted,
      );
      await t.pumpAndSettle();
      expect(find.text('explicit'), findsOneWidget);
      expect(policies, 0);
      expect(b.showError(danger), ErrorAdmission.accepted);
      await t.pumpAndSettle();
      expect(policies, 1);
      expect(backups, 1);
      expect(find.text('critical'), findsOneWidget);
      expect(find.text('private'), findsNothing);
      expect(danger.toJson(), before);
      expect(b.errorCount, 1);
      expect(b.showError(event('ignored')), ErrorAdmission.suppressed);
      b.resetErrors();
    },
  );

  for (final bool throws in <bool>[true, false]) {
    testWidgets(
      'invalid fallback rejected without recursion (throws=$throws)',
      (WidgetTester t) async {
        int calls = 0;
        final BlocUserNotifications b = await mount(
          t,
          config: ErrorNotificationConfig(
            dangerFallback: (_) {
              calls++;
              if (throws) {
                throw StateError('failed');
              }
              return decision('cancel', cancel: true);
            },
          ),
        );
        expect(b.showError(danger), ErrorAdmission.invalidPresentation);
        expect(t.takeException(), isStateError);
        expect(calls, 1);
        expect(b.errorCount, 0);
      },
    );
  }

  testWidgets('identity and reserved capacity are deterministic', (
    WidgetTester t,
  ) async {
    final List<String> diagnostics = <String>[];
    final BlocUserNotifications b = await mount(
      t,
      config: ErrorNotificationConfig(
        dangerFallback: fallback,
        onDiagnostic: (ErrorItem e) => diagnostics.add(e.code),
      ),
    );
    ErrorAdmission add(String operation, String key) => b.showError(
      event('same'),
      operationId: operation,
      deduplicationKey: key,
      presentation: decision(operation),
    );
    expect(add('A', '1'), ErrorAdmission.accepted);
    expect(add('A', '1'), ErrorAdmission.duplicate);
    expect(add('B', '1'), ErrorAdmission.accepted);
    expect(add('A', '2'), ErrorAdmission.accepted);
    for (int i = 0; i < 11; i++) {
      expect(
        b.showError(event('same'), presentation: decision('x')),
        ErrorAdmission.accepted,
      );
    }
    expect(add('C', '1'), ErrorAdmission.queueFull);
    expect(
      b.showError(
        event('same', ErrorLevelEnum.danger),
        operationId: 'A',
        deduplicationKey: '1',
      ),
      ErrorAdmission.accepted,
    );
    expect(b.showError(danger), ErrorAdmission.accepted);
    expect(b.showError(danger), ErrorAdmission.queueFull);
    expect(add('A', '1'), ErrorAdmission.duplicate);
    expect(b.errorCount, 16);
    expect(diagnostics, <String>[
      'notifications.queueFull',
      'notifications.queueFull',
    ]);
    await t.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('same'), findsOneWidget);
    expect(add('C', '1'), ErrorAdmission.accepted);
    b.resetErrors();
  });

  testWidgets('toast clock, deadline at equality, hidden expiry and reset', (
    WidgetTester t,
  ) async {
    Duration now = Duration.zero;
    final BlocUserNotifications b = await mount(
      t,
      config: ErrorNotificationConfig(
        dangerFallback: fallback,
        elapsed: () => now,
      ),
    );
    expect(b.showError(severe, validFor: Duration.zero), ErrorAdmission.stale);
    b.showError(event('brief'));
    now = const Duration(seconds: 7);
    await t.pump(now);
    expect(b.errorCount, 0);
    b.showError(
      severe,
      deduplicationKey: 'key',
      validFor: const Duration(seconds: 2),
    );
    now += const Duration(seconds: 1);
    expect(
      b.showError(severe, deduplicationKey: 'key'),
      ErrorAdmission.duplicate,
    );
    b.showError(danger);
    now += const Duration(seconds: 1);
    await t.pump(const Duration(seconds: 1));
    expect(b.errorCount, 1);
    b.resetErrors();
    expect(
      b.showError(severe, deduplicationKey: 'key'),
      ErrorAdmission.accepted,
    );
    b.resetErrors();
    await t.pumpAndSettle();
  });

  testWidgets(
    'interrupt acknowledgement, preserve decisions, reject stale callbacks',
    (WidgetTester t) async {
      final BlocUserNotifications b = await mount(t);
      final List<String> actions = <String>[];
      b.showError(severe);
      await t.pumpAndSettle();
      final DsDialogWidget<Object> previous = t.widget<DsDialogWidget<Object>>(
        find.byType(DsDialogWidget<Object>),
      );
      b.showError(
        danger,
        operationId: 'A',
        presentation: decision('A', action: (_) => actions.add('A')),
      );
      b.showError(
        danger,
        operationId: 'B',
        presentation: decision('B', action: (_) => actions.add('B')),
      );
      await t.pumpAndSettle();
      final Finder open = find.text('Open');
      expect(find.text('A'), findsOneWidget);
      await t.tap(open);
      await t.tap(open);
      await t.pumpAndSettle();
      expect(actions, <String>['A']);
      expect(find.text('B'), findsOneWidget);
      await t.tap(open);
      await t.pumpAndSettle();
      previous.onSelected(true);
      await t.pumpAndSettle();
      expect(find.text('notice'), findsOneWidget);
      expect(actions, <String>['A', 'B']);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(b.errorCount, 0);
      b.showError(
        event('warn'),
        presentation: decision(
          'edit',
          cancel: true,
          action: (bool leave) => actions.add(leave ? 'leave' : 'stay'),
        ),
      );
      b.showError(danger);
      await t.pumpAndSettle();
      expect(find.text('edit'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(actions.last, 'stay');
      expect(find.text('critical'), findsOneWidget);
      await t.tapAt(const Offset(4, 4));
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(b.errorCount, 1);
    },
  );

  testWidgets(
    'causality survives await, siblings share budget and exception is isolated',
    (WidgetTester t) async {
      final BlocUserNotifications b = await mount(t);
      final List<ErrorAdmission> results = <ErrorAdmission>[];
      b.showError(
        danger,
        presentation: decision(
          'A',
          action: (_) async {
            await Future<void>.value();
            results.add(b.showError(danger, deduplicationKey: 'different'));
            results.add(
              b.showError(
                event('B'),
                presentation: decision(
                  'B',
                  action: (_) async {
                    await Future<void>.value();
                    results.add(b.showError(danger));
                    results.add(b.showError(event('C')));
                  },
                ),
              ),
            );
            await Future<void>.value();
            results.add(b.showError(event('sibling')));
          },
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(find.text('B'), findsOneWidget);
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(results, <ErrorAdmission>[
        ErrorAdmission.recoveryCycle,
        ErrorAdmission.accepted,
        ErrorAdmission.recoveryCycle,
        ErrorAdmission.recoveryCycle,
        ErrorAdmission.recoveryCycle,
      ]);
      expect(b.showError(danger), ErrorAdmission.accepted);
    },
  );

  testWidgets(
    'session and scope invalidation discard selection before delivery',
    (WidgetTester t) async {
      final BlocUserNotifications b = await mount(t);
      final ErrorNotificationScope a = b.createErrorScope();
      final ErrorNotificationScope other = b.createErrorScope();
      int calls = 0;
      b.showError(
        danger,
        scope: a,
        presentation: decision('A', action: (_) => calls++),
      );
      b.showError(danger, scope: other, presentation: decision('B'));
      await t.pumpAndSettle();
      await t.tap(find.text('Open'));
      b.invalidateScope(a);
      await t.pumpAndSettle();
      expect(calls, 0);
      expect(find.text('B'), findsOneWidget);
      expect(b.showError(danger, scope: a), ErrorAdmission.stale);
      b.resetErrors();
      expect(b.showError(danger, scope: other), ErrorAdmission.stale);
      expect(b.showError(danger), ErrorAdmission.accepted);
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
      expect(b.showError(danger), ErrorAdmission.unavailable);
    },
  );

  testWidgets(
    'banner retries, hiding, dismissal, late completion and old toast channel',
    (WidgetTester t) async {
      final BlocUserNotifications b = await mount(t);
      final Completer<void> retry = Completer<void>();
      int calls = 0;
      b.showToast('old', duration: const Duration(seconds: 1));
      final ErrorPresentation banner = ErrorPresentation.banner(
        title: 'offline',
        actionLabel: 'Retry',
        onAction: () {
          calls++;
          return retry.future;
        },
        dismissible: true,
      );
      expect(
        b.showError(event('net'), presentation: banner),
        ErrorAdmission.invalidPresentation,
      );
      b.showError(event('net'), presentation: banner, deduplicationKey: 'link');
      await t.pumpAndSettle();
      expect(b.toast.text, 'old');
      await t.tap(find.text('Retry'));
      await t.tap(find.text('Retry'));
      await t.pump();
      expect(calls, 1);
      b.showError(danger);
      await t.pumpAndSettle();
      expect(find.text('offline'), findsNothing);
      b.dismissBanner('link');
      b.dismissBanner('link');
      b.clear();
      retry.complete();
      await t.pumpAndSettle();
      expect(find.text('critical'), findsOneWidget);
      expect(b.errorCount, 1);
    },
  );

  for (final bool policy in <bool>[false, true]) {
    testWidgets(
      'root router consumes modal back and preserves form (policy=$policy)',
      (WidgetTester t) async {
        final Completer<bool> approval = Completer<bool>();
        final PageRegistry registry = PageRegistry(<String, PageWidgetBuilder>{
          'home': (_, __) => const Scaffold(body: Text('home')),
          'detail': (_, __) => const Scaffold(body: TextField()),
        });
        final AppManager app = AppManager(AppConfig.dev(registry: registry));
        addTearDown(app.dispose);
        await t.pumpWidget(
          JocaaguraApp(
            appManager: app,
            registry: registry,
            errorNotifications: ErrorNotificationConfig(
              dangerFallback: fallback,
            ),
            userBackNavigationPolicy: policy ? (_) => approval.future : null,
          ),
        );
        await t.pumpAndSettle();
        app.push('/detail');
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), 'Saved draft');
        final MyAppRouterDelegate delegate =
            t
                    .widget<JocaaguraThemedRouterApp>(
                      find.byType(JocaaguraThemedRouterApp),
                    )
                    .routerDelegate
                as MyAppRouterDelegate;
        final Future<bool>? pending = policy ? delegate.popRoute() : null;
        app.notifications.showError(danger);
        if (policy) {
          approval.complete(true);
          await pending;
        }
        await t.pumpAndSettle();
        expect(await delegate.popRoute(), isTrue);
        await delegate.setNewRoutePath(
          NavStackModel.single(
            const PageModel(name: 'home', segments: <String>['home']),
          ),
        );
        await t.pumpAndSettle();
        expect(app.pageManager.stack.top.name, 'detail');
        expect(find.text('critical'), findsOneWidget);
        app.notifications.resetErrors();
        app.notifications.showError(severe);
        await t.pumpAndSettle();
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(app.notifications.errorCount, 0);
        expect(find.text('Saved draft'), findsOneWidget);
      },
    );
  }
}
