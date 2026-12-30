# Changelog
<!-- master-sync: 07d115f3fdadb4bb44653b5fd065b2abc8b40e3c -->

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [5.5.0] - 2026-12-30

### Added

- Navigate circular or finite stacks with `DsSwipeDeckWidget` using gestures
  or `DsSwipeDeckController`. Use `DsSwipeDeckEvent` to track each action.
  The examples cover pagination and a survey that ends after the last card.
- Display fractional progress with `DsStarWidget`. A circular clip fills the
  star from left to right while preserving its outline. Customize the size,
  gradient, colors and shadow or use the design system defaults.
- Distribute progress across a row of stars with `DsGroupStarWidget`. Padding
  and spacing scale with the stars. The row is static by default. Set
  `animate: true` to animate the fill and synchronized spin, or replay the
  sequence in the gallery. The widget respects reduced motion settings.

### Fixed

- Render the `<appName>.<feature>` policy ID pattern as literal code in
  `ModelAclSnapshot` documentation so Dartdoc preserves both placeholders.

## [5.4.3] - 2026-12-30

### Added

- Show progress in a passive row of stars with `DsGroupStarWidget` (#213).
  The row distributes fractional completion from left to right and scales
  the stars, spacing and configurable padding together.
- Set `animate: true` to grow each star as it fills, including the last partial
  star. All stars then spin together around their own centers. Decreases drain
  without a new spin. The group honors reduced motion and stays static by default.
- Adjust progress, toggle animation and replay the sequence in the DS gallery.

## [5.4.2] - 2026-12-29

### Added

- Add `DsStarWidget` with a circular left-to-right fill mask, a continuous
  outline and optional image semantics (#210).
- Customize the size, radial gradient, colors and shadow opacity. Compare
  five fill levels in the DS gallery with theme colors and the Jugoso palette.

## [5.4.1] - 2026-12-29

### Added

- Browse arbitrary widgets in a circular or finite stack with
  `DsSwipeDeckWidget` (#209). Swipe in either direction, tap the front
  widget or use `DsSwipeDeckController` to advance or select a specific item.
- Use `DsSwipeDeckEvent` to distinguish gestures and programmatic navigation.
  Finite decks deliver the last action before calling `onCompleted` once.
- Explore the component in the DS gallery and in two runnable examples
  covering interactive pagination and a ten-question survey with DS buttons.

## [5.4.0] - 2026-12-08

### Added

- Opt into typed, application-wide `ErrorItem` notifications with
  `ErrorNotificationConfig` and `BlocUserNotifications.showError` (#205).
  Choose diagnostics, temporary toasts, persistent banners or typed DS dialogs.
- Coordinate scoped cancellation, bounded priorities, deduplication, recovery
  callbacks and user back navigation while preserving the classic toast API.
- Exercise notification scenarios in `example/lib/notifications_example.dart`.

## [5.3.1] - 2026-12-07

### Added

- Add typed acknowledgement and decision dialogs with `DsDialogWidget`,
  `DsDialogSpec`, `DsDialogAction`, `DsDialogBackBehavior` and `showDsDialog`.
  Separate danger headers from destructive actions, focus the safe choice
  explicitly and return no choice on external dismissal.
- Support optional focus nodes on DS action buttons and form actions.
- Add `DsBannerWidget` for persistent, non-modal messages with a controlled
  action and independent dismissal. Document both components and the existing
  toast in the Feedback gallery.

## [5.3.0] - 2026-11-20

This release consolidates the changes from 5.2.1 through 5.2.21.

### Added

- Reexport `text_responsive ^1.3.0` from the main library and a dedicated entry
  point. Provide DS text widgets for Material typography roles, inline text,
  and paragraphs.
- Provide DS icons, compact grid items, loading indicators, and icon, primary,
  secondary, and dropdown buttons. The action button family supports controlled
  interaction states.
- Provide controlled text, password, email, number, date, date range, and time
  fields. Select, autocomplete, radio, checkbox, switch, and chip fields use
  `ModelFieldState` with consumer-owned validation. Autocomplete updates
  suggestions without another edit and preserves the cursor and IME composition.
- Provide linear forms with `DsFormStepperWidget` and adaptive primary and
  secondary actions with `DsFormActionsWidget`.
- Document the public DS widgets in the index and show interactive examples
  in both gallery themes, including keyboard navigation and text at 200%.

### Changed

- Share action layout between standalone form actions and the stepper, and
  option validation across select, radio, and chip fields.

## [5.2.21] - 2026-11-20

### Added

- Add `DsAutocompleteInputWidget` for free-form text, consumer-filtered
  suggestions in `ModelFieldState`, keyboard selection, and optional submission.
  Late suggestions appear without another edit and preserve the cursor and
  IME composition.
- Document the field in the DS index and demonstrate late results, field
  states, and text at 200% in both gallery themes (#197).

## [5.2.20] - 2026-11-20

### Added

- Add `DsChipsSelectWidget` for controlled multiple selection with a strict
  JSON array of strings. Proposals remove duplicates and preserve stored
  order and unavailable keys.
- Document the field in the DS index and demonstrate selection, validation,
  empty and blocked states, and text at 200% in both gallery themes (#195).

### Changed

- Share option validation across select, radio, and chip fields.

## [5.2.19] - 2026-11-20

### Added

- Add `DsRadioGroupFieldWidget` for controlled single selection with visible
  radio rows, keyboard navigation, and consumer-owned validation.
- Document the field in the DS index and show localized empty, error, and
  blocked states with text at 200% in both gallery themes (#193).

## [5.2.18] - 2026-11-20

### Added

- Add `DsSwitchFieldWidget` for on/off preferences stored as `'true'` or
  `'false'` in `ModelFieldState`. Support full-row activation, native dragging,
  and consumer-owned validation with an accessible switch.
- Document the field in the DS index and demonstrate its states with text
  at 200% in both gallery themes (#191).

## [5.2.17] - 2026-11-20

### Added

- Add `DsCheckboxFieldWidget` for binary form choices stored as `'true'`
  or `'false'` in `ModelFieldState`. The full row supports activation and
  exposes one accessible checkbox with consumer-owned validation.
- Document the field in the DS index and demonstrate its states with text
  at 200% in both gallery themes (#189).

## [5.2.16] - 2026-11-20

### Added

- Add `DsTimeInputWidget` for a localized time of day stored as `HH:mm` in
  `ModelFieldState`. Select a time with the clock or by typing and leave
  validation to the consumer.
- Document the time field in the DS index and show 12- and 24-hour formats,
  field states, and text at 200% in both gallery themes (#187).

## [5.2.15] - 2026-11-20

### Added

- Add `DsDateRangeInputWidget` for inclusive calendar ranges, including a
  single day. Store `start` and `end` as `yyyy-MM-dd` strings in a controlled
  JSON value and support both calendar selection and typed dates.
- Give both editors and the date summary room in the landscape dialog while
  preserving the Material text scaling cap. Document the field in the DS
  index and show its states in both gallery themes (#185).

## [5.2.14] - 2026-11-19

### Added

- Add `DsDateInputWidget` for calendar dates backed by `ModelFieldState`.
  Display localized dates, store `yyyy-MM-dd`, and support calendar selection
  and typed input within inclusive date bounds.
- Document the field in the DS index and demonstrate its states and text at
  200% in both gallery themes (#183).

## [5.2.13] - 2026-11-19

### Changed

- Use `DsFormActionsWidget` in `DsFormStepperWidget` so visible actions share
  the available width or stack when their labels need more room. Preserve the
  stepper's API, keyboard traversal, and back-action lock during loading.
- Update the DS index and gallery to demonstrate the shared layout with long
  labels and text at 200% in both themes (#181).

## [5.2.12] - 2026-11-19

### Added

- Add `DsFormActionsWidget` with a primary action and an optional secondary
  action. Lay them out at equal widths when their scaled labels fit and stack
  them when space is limited. Each action has its own state, loading indicator,
  and accessible loading announcement.
- Document the widget in the DS index and show its states and text at 200% in
  both gallery themes. Cancel superseded demo timers so rapid taps leave no
  pending callbacks when the preview is disposed (#179).

## [5.2.11] - 2026-11-19

### Added

- Add `DsFormStepperWidget` and `DsFormStep` for controlled linear forms.
  Request adjacent steps and submission through DS actions, keep values and
  errors in the consumer, and block navigation during loading.
- Group keyboard navigation within each form and move focus to the active step
  heading on accepted transitions. Document the stepper and show it in light
  and dark gallery previews with text at 200% (#177).

## [5.2.10] - 2026-11-19

### Added

- Add `DsNumberInputWidget`, a single-line field with configurable signed
  and decimal keyboard options and consumer-owned validation through
  `ModelFieldState`. Preserve leading zeros, signs, and separators when
  editing, pasting, or submitting.
- Document the field in the DS index and show its states and text at 200%
  in both gallery themes (#175).

## [5.2.9] - 2026-11-19

### Added

- Add `DsEmailInputWidget`, a single-line email field with `ModelFieldState`
  validation, configurable autofill and optional keyboard submission. Preserve
  spaces and case during editing and submission. Document the field and show
  its states and text at 200% in the DS gallery (#173).

### Fixed

- Restore keyboard selection and copying in read-only DS text fields on the
  web while exposing their values as readable text to assistive technology.

## [5.2.8] - 2026-11-19

### Added

- Add `DsPasswordInputWidget`, a single-line password field with
  `ModelFieldState` validation, an accessible visibility toggle and
  configurable autofill. Preserve the selection while toggling and hide
  the password again when focus leaves the control.
- Allow paste while editing and block copy and cut. Document the field in
  the DS index and show its states and text at 200% in both themes (#171).

## [5.2.7] - 2026-11-19

### Added

- Add `DsTextInputWidget`, an outlined text field driven by `ModelFieldState`
  with consumer-owned validation, optional keyboard submission and multiline
  input. Preserve IME composition on validation updates and keep selection
  aligned with a preserved suffix when it shifts.
- Expose readable values in web accessibility for read-only fields. Document
  the widget and show its states and enlarged text in the DS gallery (#169).

## [5.2.6] - 2026-11-19

### Added

- Add `DsSelectInputWidget`, an outlined single-selection field that composes
  `DsDropdownButtonWidget<String>` with `ModelFieldState`. Keep validation
  controlled by the consumer and support required, read-only and disabled
  states with accessible announcements.
- Document the field in the DS index and gallery, including validation errors,
  localized option labels and enlarged text in both themes (#167).

## [5.2.5] - 2026-11-19

### Added

- Add `DsDropdownButtonWidget<T>`, a controlled, borderless single-value
  selector with `DropdownMenuItem<T>` options and `ModelInteractiveState` for
  selected values. Support keyboard navigation, multiline text at large scales,
  and a single accessible announcement for the field name and placeholder.
- Add a gallery entry and index guidance for `InputDecorator` composition and
  DS typography in textual options (#165).

## [5.2.4] - 2026-11-19

### Added

- Add `DsPrimaryButtonWidget` for filled primary actions and
  `DsSecondaryButtonWidget` for outlined supporting actions. Both support
  multiline `labelLarge` text, 48 × 48 minimum activation targets, controlled
  states, semantic color fallbacks and a replaceable `DsLoading` that keeps the
  action label visible.
- Replace the local button demos with public catalog entries. Show both actions
  in light and dark themes alongside state and enlarged-text examples (#163).

## [5.2.3] - 2026-11-19

### Added

- Add `DsIconButtonWidget` with a 32 px circular surface, 48 × 48 px activation
  target, controlled states, semantic colors and a configurable loading indicator.
  Document filled and outlined variants in the DS widget gallery (#161).

## [5.2.2] - 2026-11-19

### Added

- Add all Material text roles and responsive inline and paragraph DS widgets.
- Add passive and interactive grid items with shared surface variants and a
  replaceable loading indicator. Document and preview the family in the DS gallery (#159).
- Keep short labels in compact grid items and let longer or scaled labels wrap
  through `DsTextParagraphWidget` with `labelMedium`. Use ellipsis when the
  parent limits the height and preserve the full accessible name.

## [5.2.1] - 2026-11-19

### Added

- Reexport `text_responsive ^1.3.0` through the main library and the dedicated
  `jocaaguraarchetype_text_responsive.dart` entrypoint.
- Add passive `DsIconWidget` with explicit/inherited/DS appearance and accessible
  informational or decorative semantics.
- Add a DS widget index and expand the standalone gallery example with anatomy,
  usage snippets and light/dark previews for icons and responsive text (#157).
- Verify the assembled gallery against documented component IDs and render the
  icon preview as labeled cases with DS spacing, sizing and theme colors.

### Fixed

- Dispose the example-owned gallery BLoC and preserve it across app rebuilds.
- Keep synthetic master synchronization fixtures on a release version so the
  policy suite also works from development patch versions.

## [5.2.0] - 2026-11-18

### Added

- Add light and dark gallery previews for `DsLayeredSurfaceWidget` and
  `DsInteractiveBuilder` (#152).

### Fixed

- Apply the full Design System to the gallery and both preview panels. Read
  spacing, elevation and default layer opacity from tokens while respecting
  caller overrides and preserving model theme extensions.
- Keep the active page and custom gallery catalog when changing the Design
  System. Release gallery-owned BLoCs while keeping caller-owned BLoCs usable.

## [5.1.0] - 2026-11-12

### Changed

- Generate the SSH public-key companion before signing automatic synchronization
  merges, supporting PEM signing keys.
- Automatically propose signed master-to-develop synchronization PRs after
  successful releases, preserving the current version and requiring human review.
- Synchronize master history back into develop after the documentation squash,
  retaining 5.1.0 and documenting the post-release history synchronization step.
- Preserve 5.1.0 for certification-only promotion to master; the publication
  policy detects the hosted version and skips tag dispatch and upload.
- Document the completed 5.1.0 publication certificate and require both push
  and workflow_dispatch in pub.dev, retaining the required pub.dev environment.
- Reconcile the prior squash release history without changing the validated
  package code. Readiness probes can be dispatched manually after bootstrap;
  unrelated PRs do not require publication-environment access.

### Added

- `DsLayeredSurfaceWidget` and `DsOrganicTexturePainter`, adapted from the
  Bienvenido application, with design-system radius tokens, gradient/texture/
  overlay composition, optional padding/borders and clamped opacity.
- GitHub Actions release orchestration from master using immutable version
  tags, exact merged-PR provenance, signed OIDC identity, hosted-version checks,
  release CI, dry-run and post-upload verification. Real readiness evidence and
  trusted publisher configuration are required before automatic uploads.

## [5.0.0] - 2026-11-12

### Changed

- Reconcile the previous 4.6.0 release history with develop so the validated
  5.0.0 release can merge into master without reverting its SDK or API migration.
- **Breaking:** use standalone `material_ui ^1.11.0` and `cupertino_ui ^1.1.6`
  throughout the public theme/navigation APIs, tests, examples and documentation.
  Consumers must migrate design-library dependencies and imports together.
- **Breaking:** require Flutter >=3.50.0 and Dart >=3.14.0 <4.0.0,
  matching the domain candidate's homologated SDK requirements.
- Adopt the official hosted `jocaagura_domain ^2.0.0` release, with transitive
  `jocaagura_domain_core ^1.3.0`, replacing the previously certified Git snapshot.
- Remove the root `publish_to: none` integration restriction now that all
  package dependencies are published. Keep the example non-publishable.
- Remove obsolete lint rules and adopt Dart 3.13 initializing formals without
  changing public argument names. Document consumer migration and release steps.
- Reformat the source with the formatter enabled by the Dart 3.13 language
  constraint. Update the example's web bootstrap and include Cupertino icon fonts.
- Revalidate the homologated domain candidate on Flutter 3.50.0/Dart 3.14.0,
  publish the integration certificate, and skip repeated PR version increments
  when the version already matches the increment calculated from the PR base.
- Validate the hosted domain 2.0.0 release before publication, replace the
  wall-clock-dependent delay test with deterministic virtual time, and exclude
  the temporary local review diff from package archives.

### Fixed

- Cancel pending default and custom toast timers when `AppManager` disposes
  `BlocUserNotifications`, preserving idempotent disposal. Fixes #133.
- Cancel previous auto-close timers when clearing or replacing toasts so older
  notifications cannot dismiss their replacements prematurely.
- Add eight deterministic regression tests for notification disposal and
  replacement across default and custom durations.

## [4.6.0] - 2026-09-09

### Added

- Optional application-owned `UserBackNavigationPolicy` for system back,
  Navigator pops, iOS gestures, browser history and `PageAppBar`. Rejected
  requests leave `PageManager` unchanged and are never replayed. The app shells
  wire history URL restoration automatically; direct router users can use
  `UserBackRouteInformationProvider`. Programmatic stack resets/replacements
  remain available and navigation without a policy keeps its existing behavior.
- A runnable user-back-navigation example and deterministic regression tests
  for rejection, subsequent approval, gestures, history and stale decisions.
- Guarded pops preserve Flutter local history, route results and result
  callbacks. Recognized browser history entries distinguish repeated URIs by
  their target stack index. Policy lifecycle state guarantees are documented.
- Flutter PopScope vetoes precede local-history consumption, and equal method
  tear-offs preserve pending policy decisions across rebuilds. Multi-entry
  Forward applies the destination without restoring discarded intermediate
  pages; this single-stack limitation is documented and regression-tested.

## [4.5.1] - 2026-09-08

### Fixed

- Fixed `MySnackBarWidget` exposing a full-screen residual semantics region
  while no notification was visible on Flutter Web. Notification semantics
  are now limited to the visible toast and removed after its exit transition,
  preserving live-region announcements, actions, dismissal, and the existing
  public API.

## [4.5.0] - 2026-06-15

### Added

* Internationalization foundation

  * Added `LanguageLocaleMapper` to provide deterministic bidirectional conversion between domain `ModelLanguage` values and Flutter `Locale`.
  * Added `LanguageResolutionPolicy` to deterministically resolve preferred languages against supported languages and an explicit fallback.
  * Added support for language, script, and region matching while preventing explicit script conflicts.
  * Added deterministic fallback behavior and supported-language ordering for resolution ties.
* Internationalization unit tests

  * Added coverage for language-only, regional, script-specific, undetermined, and roundtrip locale mappings.
  * Added coverage for exact matches, preferred-language ordering, script and region matching, generic languages, compatible variants, fallback resolution, incompatible scripts, empty collections, and deterministic tie-breaking.
  * `LanguageLocaleMapper`: 100% line coverage.
  * `LanguageResolutionPolicy`: 100% line coverage.

### Changed

* Updated `jocaagura_domain` dependency from `^1.42.0` to `^1.43.0` to consume the new internationalization domain models and DTO contracts.
* Updated asynchronous `Either` handling in `DefaultEitherFlowBridge` and `RepositoryThemeImpl` with explicit awaiting for compatibility with the current Flutter/Dart toolchain.
* Updated analyzer exclusions for generated build and platform directories in both the package and example configuration to preserve clean analysis with current Flutter tooling.

### Compatibility

* The release is backward compatible with the existing public API.
* Existing consumers are not required to adopt the new internationalization APIs.
* The new internationalization layer establishes the first integration phase between Jocaagura domain language models and Flutter localization primitives.

## [4.4.0] - 2026-06-15

### Added

- Se actualiza la version de jocaagura_domain a la 1.42.0 para subsanar la compatibilidad web.

## [4.3.0] - 2026-05-02

### Added

- Se agregó `ModelInteractiveState` como modelo inmutable reutilizable para representar estados interactivos controlados en componentes de UI.
  - Soporta estados habilitado, cargando, visible, seleccionado, razón, error e intención semántica.
  - Incluye serialización/deserialización JSON.
  - Incluye getters derivados como `canInteract`, `hasError`, `hasReason`, `isBlocked` y helpers de feedback.
  - Incluye pruebas round-trip para estados default, loading, error, selected, disabled y fallback semántico.

- Se agregó `DsInteractiveBuilder`.
  - Permite interpretar visualmente un `ModelInteractiveState`.
  - Soporta builders específicos para estados hidden, loading, error, selected, disabled y enabled.
  - Define prioridad de render determinística:
    `hidden → loading → error → selected → disabled → enabled`.
  - Incluye widget tests para prioridad de render y comportamiento fallback.

- Se agregó la base funcional de la galería del Design System.
  - Se agregó `GalleryPreviewBuilder`.
  - Se agregó `SideBySideWidget` para comparar un mismo preview en tema claro y oscuro.
  - Se agregó `DesignSystemGalleryCoverPage`.
  - Se agregó `DesignSystemGalleryPage`.
  - Se agregó `DsGalleryPage` como shell principal de la galería.
  - Se agregó `BlocGallery` para administrar estado, página actual, páginas por defecto y navegación interna sin depender de `Navigator`.
  - Se agregó `ModelDsGalleryState` y `ModelDsGalleryPageEntry`.
  - Se agregó `DsGalleryNavigationControls`.
  - Se agregó `DsGalleryIndexPage`.

- Se agregaron páginas de previsualización para modelos del Design System.
  - `ModelThemeDataPage`.
  - `TextThemePage`.
  - `ModelDsExtendedTokensPage`.
  - `ModelSemanticColorsPage`.
  - `ModelDataVizPalettePage`.

- Se agregó `defaultModelDesignSystem()` para examples, pruebas y uso fallback de la galería.

- Se agregó ejemplo de uso de la galería.
  - Muestra cómo montar `DsGalleryPage`.
  - Muestra cómo extender la galería con entradas personalizadas usando `ModelDsGalleryPageEntry`.
  - Muestra previews de widgets mediante `DesignSystemGalleryPage`.
  - Muestra el uso de `SideBySideWidget` como herramienta de comparación light/dark.
  - Incluye páginas de ejemplo para botones DS, tipografía DS y `DsInteractiveBuilder`.

### Changed

- Dependencia `jocaagura_domain` actualizada y alineada a `1.40.0`.

- Se mejoró la implementación de `SideBySideWidget` para funcionar correctamente dentro de páginas scrollables de la galería.
  - Se reemplazaron árboles anidados de `MaterialApp` por paneles aislados con `Theme`.
  - Se agregó altura explícita para el preview.
  - Se hizo más seguro su uso dentro de `SingleChildScrollView`, `Column` y layouts de galería.

- Se refinó el enfoque de la galería DS para usar `ModelDsComponentAnatomy` como contrato principal de metadata para portada, páginas de widgets y documentación visual.

### Fixed

- Se corrigió el comportamiento de preview de `SideBySideWidget` al renderizarse dentro de una página scrollable del example.
  - Ahora el preview muestra de forma confiable los paneles light y dark.
  - Se evita que el preview desaparezca por constraints verticales no acotadas.

### Tests

- Se agregaron pruebas round-trip para `ModelInteractiveState`.
- Se agregaron widget tests para `DsInteractiveBuilder`.
- Se agregaron pruebas de `BlocGallery` para `next`, `previous`, `goTo`, `reset` y navegación al índice.
- Se agregaron widget tests para `DsGalleryPage`, `DsGalleryIndexPage` y `SideBySideWidget`.
- Se agregaron widget tests tipo smoke para las páginas de previsualización de modelos DS.

### Notes

- La galería DS se enfoca en esta versión en estructura, contratos y comportamiento funcional de previsualización.
- El refinamiento visual, composición responsive y pulido final de la galería quedan diferidos a un issue dedicado.

## [4.2.0] - 2026-03-24

### Changed
- Dependencia `jocaagura_domain` actualizada y alineada a `1.39.0`.
- Validada la retrocompatibilidad del arquetipo con `jocaagura_domain 1.39.0` en compilación, análisis y pruebas.

### Docs
- README general reestructurado para reflejar el estado actual del arquetipo.
- Se documentó explícitamente la compatibilidad con `jocaagura_domain 1.39.0`.
- Se añadió un bloque destacado para enfatizar el soporte nativo del paquete a Design System:
  - `ModelDesignSystem`
  - `ModelThemeData`
  - `ModelDsExtendedTokens`
  - `ModelSemanticColors`
  - `ModelDataVizPalette`
  - `BlocDesignSystem`
  - widgets de edición e import/export

### Compatibility
- Upgrade considerado retrocompatible para `jocaaguraarchetype`.
- No se requirieron ajustes funcionales obligatorios en widgets, flujos, formularios ni bootstrap transversal.

## [4.1.0] - 2026-01-21

> **Release acumulada** que integra **4.0.1 → 4.0.6**. Enfoque: Sistema de Diseño serializable, utilidades de ACL, y toolchain para análisis/simulación de flujos.

### Added
- **Design System (4.0.1–4.0.4)**
    - `ModelThemeData`: representación serializable de **ThemeData** (colores, tipografías, text scaling).
    - `ModelDsExtendedTokens`: **tokens extendidos** (spacing, border radius, elevation, animation durations) + validación y documentación.
    - `ModelDesignSystem`: contenedor integral que **orquesta** `ModelThemeData` y `ModelDsExtendedTokens`.
    - `ModelDataVizPalette` y `ModelSemanticColors`: paletas para **visualización** y **colores semánticos** (éxito/advertencia/error/info).
    - `ModelDsComponentAnatomy`: anatomía de componentes (botón, tarjeta, modal, etc.).
    - **Showcase** `ModelSystemExamples`: ejemplo de composición DS + DataViz + Semantic.
    - **Widgets DS**:
        - `DsTextThemeEditorWidget`: edición y previsualización de tipografías.
        - `DsImportExportWidget`: import/export JSON de configuraciones completas.

- **ACL (4.0.5)**
    - `ModelAclSnapshot`: snapshot serializable de permisos por **recurso/acción**.
    - `AclBridge`: mapeo entre `ModelAclSnapshot` y estructuras internas.
    - `HelperAclErrors`: utilidades para errores comunes (denegado, no encontrado).
    - `BlocAcl`: BLoC para **cargar/actualizar/verificar** permisos.
    - **Documentación** detallada del flujo de ACL y su integración con el DS.

- **Flow Analysis & Simulation (4.0.6)**
    - **Análisis**: `FlowAnalyzer`, `FlowAnalysisReport`, `FlowValidationIssue`, `FlowValidator`, `FlowValidatorReport`.
    - **Simulación**: `FlowSimulationPlan`, `FlowSimulator`, `FlowTraceEntry`, `FlowAuditSnapshot`.
    - **Soporte `Either`**: validación, auditoría y trazas **reproducibles** de flujos.

### Changed
- **ModelDesignSystem** amplía alcance: integra **DataViz** y **Semantic Colors**.
- **ModelFieldState**: soporte `errorTextToInput` (interoperabilidad con inputs que esperan `null` en lugar de `''`).
- **Dependencias**: `jocaagura_domain` actualizado a **1.38.0** para soportar `ModelAclSnapshot` y casos de uso asociados.

### Docs
- Guías y ejemplos:
    - **DS**: definición de tokens, composición de `ModelDesignSystem`, showcase.
    - **ACL**: ejemplo de implementación end-to-end.
    - **Flujos**: pipeline de **análisis/validación** y **simulación** con reportes reproducibles.

### Migration notes
- **Adopción DS**: migra temas y tokens existentes a `ModelDesignSystem`. Usa `DsImportExportWidget` para intercambio JSON.
- **ACL**: si tenías permisos dispersos, centraliza en `ModelAclSnapshot` y usa `AclBridge` para el mapeo.
- **Flujos**: para diagnosticar decisiones en pipelines `Either`, define **planes de simulación** con `FlowSimulationPlan` y genera auditorías con `FlowAuditSnapshot`.

> **Compatibilidad:** Cambios no rompientes dentro del rango **4.0.x → 4.1.0**. Requiere `jocaagura_domain >= 1.38.1` para las funciones de ACL.


## [4.0.6] - 2026-01-20
### Added
- FlowAnalysisReport: modelo serializable para resultados de análisis de flujos.
- FlowAnalyzer: servicio/contrato para analizar flujos Either y generar reportes.
- FlowAuditSnapshot: snapshot auditable del estado del flujo y sus decisiones.
- FlowSimulationPlan: plan de simulación parametrizable para flujos Either.
- FlowSimulator: ejecutor de simulaciones de flujos con trazas reproducibles.
- FlowTraceEntry: entrada granular del rastro de ejecución de un flujo.
- FlowValidationIssue: representación estandarizada de hallazgos/errores en validación.
- FlowValidator: contrato para validar flujos y producir issues.
- FlowValidatorReport: reporte agregado de validaciones de flujos.

## [4.0.5] - 2026-01-20

### Added
- ModelAclSnapshot: modelo serializable para representar snapshots de listas de control de acceso (ACL) con permisos detallados por recurso y acción.
- AclBridge: clase puente para mapear entre ModelAclSnapshot y estructuras de permisos internas del sistema.
- HelperAclErrors: utilidades para manejar errores comunes relacionados con ACL (permiso denegado, recurso no encontrado).
- BlocAcl: BLoC para gestionar el estado de ACL, incluyendo carga, actualización y verificación de permisos.
- Doocumentacion detallada del ejemplo de impleemntacion del flujo de ACl y Design system.

### Changed
- jocaagura_domain actualizado a la versión 1.38.0 para soportar ModelAclSnapshot y sus casos de uso asociados.

## [4.0.4] - 2026-01-15

### Added
- ModelDataVizPalette: modelo serializable para representar paletas de visualización de datos (colores primarios, secundarios, de acento y de fondo).
- ModelSemanticColors: modelo serializable para representar colores semánticos adicionales (éxito, advertencia, error, información).
- ModelDsComponentAnatomy: modelo serializable para representar la anatomía de componentes del sistema de diseño (botones, tarjetas, modales).
- ModelSystemExamples: ejemplo tipo showcase que ilustra cómo combinar ModelDesignSystem, ModelDataVizPalette y ModelSemanticColors en una configuración completa del sistema de diseño.
- DsTextThemeEditorWidget: widget interactivo para editar y previsualizar ModelTextTheme dentro de ModelDesignSystem.
- DsImportExportWidget: widget para importar y exportar configuraciones completas de ModelDesignSystem en formato JSON.

### Changed
- ModelDesignSystem ahora incluye ModelDataVizPalette y ModelSemanticColors para una gestión más completa del sistema de diseño.
- ModelFieldState actualizado para soportar errorTextToInput con el fin de ayudar a los input de flutter que reciben null en vez de empty.
## [4.0.3] - 2026-01-15
### Added
- Introducimos ModelDesignSystem: un modelo serializable que encapsula ModelThemeData y ModelDsExtendedTokens para una gestión integral del sistema de diseño.

## [4.0.2] - 2026-01-15
### Added
- ModelDsExtendedTokens: modelo serializable para representar tokens extendidos de espaciado, border radius, elevación y duraciones de animación.
- add comprehensive documentation and validation for ModelDsExtendedTokens and its keys

## [4.0.1] - 2026-01-15
### Added
- ModelThemeData: modelo serializable para representar ThemeData completo (colores, tipografías, text scaling).
- Extended tokens model for spacing, border radius, elevation, and animation durations

## [4.0.0] - 2025-12-14

### ⚠️ Breaking Changes
- Public APIs now depend on `AbstractAppManager` instead of the concrete `AppManager`.
  This affects (at least):
  - `JocaaguraAppShellController`
  - `JocaaguraThemedRouterApp`
  - `JocaaguraAppShell`

### ✅ Why
- **Lower coupling:** UI wiring no longer depends on the concrete archetype implementation.
- **Better testability:** enables minimal fakes/stubs for unit tests without heavy app wiring or real stream extensions.
- **Safer evolution:** internal changes in `AppManager` are less likely to ripple into consumers.

### 🔁 Migration
- Replace explicit `AppManager` types with `AbstractAppManager` where required.
- You can still keep a concrete instance, typed as the abstraction:
### Rationale
This reduces coupling in the UI layer and makes unit tests simpler and more deterministic by allowing precise fakes without requiring full app wiring.

## [3.5.3] - 2025-12-14

### Added
- **ModelFieldState:** modelo inmutable para formularios controlados con `BlocGeneral<ModelFieldState>`, con `copyWith`, banderas `isDirty/isValid` y roundtrip JSON para persistir borradores.
- **Forms Example:** `example/lib/forms_example.dart` ahora incluye el flujo multi‑paso (Email → Password → Login OK) que replica el patrón de OKANE y prueba navegación con FieldState.
- **Docs:** guía `doc/forms-flow.md` detallando el ciclo FieldState ↔ BLoC ↔ UI, mejores prácticas y casos (login, búsqueda con sugerencias).

### Changed
- **Example navigation:** el demo de formularios se divide en dos pantallas (email y password) y solo avanza si cada FieldState es válido; se reutiliza `DemoLoginFormBloc` entre pasos y se añade una pantalla de confirmación.


## [3.5.2] - 2025-12-13

### Changed
- **Responsive Flow:** el llamado a `BlocResponsive.setSizeFromContext` ahora sucede únicamente en el `builder` de `MaterialApp.router` dentro de `JocaaguraApp`, eliminando las invocaciones redundantes en widgets y mejorando la consistencia de métricas.
- **UI Widgets:** `PageBuilder`, `WorkAreaWidget`, `PageWithSecondaryMenuWidget`, menús y componentes reutilizables ahora sólo consumen métricas de `BlocResponsive`; se actualizaron tests para reflejar el flujo centralizado.
- **MySnackBarWidget:** se corrige el cálculo de `maxWidth` para evitar constraints negativas en pantallas pequeñas (side‑effect del refactor responsivo).

### Docs
- **`doc/responsive-flow.md`:** nueva guía oficial que documenta el patrón centralizado de responsividad, buenas prácticas, migración y estrategias de prueba con `setSizeForTesting`.
- **Page Builder / README:** se enlaza la guía y se documenta que `PageBuilder` ya no llama `setSizeFromContext`, orientando a los implementadores sobre el nuevo flujo.


## [3.5.1] - 2025-12-08

### Chore
- **Dependencies:** actualiza `jocaagura_domain` a **1.33.0**.

### Added
- **App Version – Gestión reactiva:**
    - Integración de **`BlocModelVersion`** para centralizar el estado de versión de la app.
- **HTTP – Obtención de versión remota:**
    - Manejo de solicitudes HTTP para **consultar la versión de la app** desde backend (flujo GET con normalización de respuesta y manejo de errores).

### Changed
- **App Version – Lógica de comparación:**
    - Refactor de la comparación de versiones (semver/build number) para decidir *update available* / *force update* usando `ModelAppVersion`.
- **HTTP – Robustez & encapsulamiento:**
    - Mejoras en el **pipeline HTTP** para la consulta de versión (normalización de payload, preparación para timeouts/offline, reutilización de helpers).

### Docs
- Guías y comentarios ampliados para:
    - Flujo de **obtención de versión** via HTTP.
    - Contratos y uso de **`ModelAppVersion`** (semántica de campos, comparación, ejemplos).

### Notes
- Cambios **no rompientes**. Asegúrate de configurar el **endpoint de versión** y, si corresponde, mapear correctamente los campos de `ModelAppVersion` (e.g., `version`, `buildNumber`, `forceUpdate`).


## [3.5.0] - 2025-11-16

### Added
- **Session – `SessionPages` (modelo único)**
    - Nueva clase que **agrega** las 7 páginas requeridas por `JocaaguraAppWithSession`:
      `splash`, `homePublic`, `login`, `homeAuthenticated`, `sessionClosed`,
      `authenticating`, `sessionError`.
- **UI – Arquitectura extensible de Page Builder (`ui/builders/`)**
    - Punto de entrada: `PageBuilder`.
    - Componentes: `PageLoadingBoundary`, `PageScaffoldShell`, `MainDrawer`, `PageAppBar`.
    - Contratos (overrides): `PageLoadingBoundaryBuilder`, `PageScaffoldShellBuilder`,
      `MainDrawerBuilder`, `PageAppBarBuilder`.
    - Extensiones UI: `ModelMainMenuModelX` (vía `Expando`).
    - Documento: `page-builder-doc.md` (guía completa y patrones de personalización).
- **UI – Secondary Menu Builder (responsive)**
    - `PageWithSecondaryMenuBuilder` con *wiring* automático a `AppManager.secondaryMenu.itemsStream`.
    - Layouts:
        - `SecondaryMenuMobileLayout` (fila flotante de acciones cuadradas; *tooltips*; animaciones).
        - `SecondaryMenuSidePanelLayout` (panel lateral para pantallas grandes; *overflow-safe*).
    - *Overrides*: `menuItemsOverride`, `mobileBuilder`, `sidePanelBuilder`.
    - Documento: `secondary-menu-builder-doc.md`.

### Changed
- **`JocaaguraAppWithSession`**
    - El constructor ahora recibe **un único** parámetro `sessionPages: SessionPages`
      (en lugar de 7 `PageModel`s). La `factory dev()` fue actualizada.
- **Alineación con Material 3 (colores y layouts)**
    - Fondos por defecto en `WorkAreaWidget`, `PageWithSecondaryMenuWidget` y
      `PageWithSecondaryMenuBuilder`: `scheme.surfaceContainerLowest` (antes `scheme.surface`).
    - `DrawerOptionWidget`: roles de color M3 para estados habilitado/inhabilitado/seleccionado/hover.
    - `SecondaryMenuSidePanelLayout`: cálculo de ancho basado en `responsive.size.width` para evitar *overflow* en pantallas pequeñas.
    - `PageAppBar`: separador después del botón Back para padding consistente; `iconSize` del botón Back ahora **responsivo** (proporcional al margen).

### Docs
- `jocaagura-app-with-session.md` actualizado para el nuevo API con `SessionPages`.
- Guías nuevas/extendidas: `page-builder-doc.md`, `secondary-menu-builder-doc.md`.

### Backwards compatibility
- **`PageBuilder`** mantiene el **mismo API público y comportamiento por defecto**; la nueva arquitectura es **opt-in** mediante *builders*.
- El cambio de colores a M3 puede ajustar ligeramente el contraste percibido en algunos temas.

### BREAKING CHANGES
- **Constructor de `JocaaguraAppWithSession`**:
    - Ahora requiere `sessionPages: SessionPages`.
    - **Migración rápida**:
      ```dart
      // Antes
      final Widget app = JocaaguraAppWithSession(
        splash: splashPage,
        homePublic: homePublic,
        login: loginPage,
        homeAuthenticated: homeAuth,
        sessionClosed: sessionClosed,
        authenticating: authenticating,
        sessionError: sessionError,
      );
  
      // Ahora
      final Widget app = JocaaguraAppWithSession(
        sessionPages: SessionPages(
          splash: splashPage,
          homePublic: homePublic,
          login: loginPage,
          homeAuthenticated: homeAuth,
          sessionClosed: sessionClosed,
          authenticating: authenticating,
          sessionError: sessionError,
        ),
      );
      ```

### Notes
- La nueva arquitectura de **Page/Secondary Menu Builders** mejora **modularidad, pruebas** y **personalización** sin obligar a copiar código del arquetipo.
- Los ajustes M3 corrigen desbordes y alineaciones sutiles en pantallas pequeñas y grandes.


## [3.4.1] - 2025-11-04

### Fixed
- **Lints / Docs:**
    - Corrige advertencia _“Angle brackets will be interpreted as HTML”_ en DartDoc (`theme_usecases.dart`) escapando o envolviendo con código para tipos genéricos (`Either<ErrorItem, ThemeState>`).
- **UI (deprecations):**
    - Reemplazo de `toastStream` **deprecated** en `page_builder.dart`:
        - Ahora se usa `textStream` (solo texto) **o** `stream<ToastMessage>` según el caso, eliminando la dependencia de la API obsoleta.

### Changed
- **env (DI/testability)** — `hotfix(env): refactor Env for improved DI and testability`
    - `Env` pasa de diseño estático a **modelo basado en instancias**:
        - Convertido a `abstract class`; `isQa`, `isProd`, `mode` ahora son **getters de instancia**.
        - La variable de compilación `_mode` continúa siendo `static`, pero se **encapsula** detrás de la instancia.
    - **`DefaultEnv`**: implementación estándar por defecto.
    - **Testing:** se añade `modeTest` opcional para **forzar modo** en pruebas.
- **AppManager**
    - Ahora **recibe un `Env`** en el constructor (por defecto, `DefaultEnv`).
    - `appMode`, `isQa`, `isProd` delegan al `Env` **inyectado** (no más accesores estáticos).

### Docs
- Actualizada la documentación de `Env` y ejemplo práctico de uso con DI.
- Notas en `page_builder.dart` sobre el uso de `textStream`/`ToastMessage` en lugar de `toastStream`.

### Migration notes
- **Casi sin rompimientos**:
    - Si no pasas `Env`, **no debes cambiar nada** (usa `DefaultEnv`).
    - Para pruebas o entornos custom, inyecta tu instancia:
      ```dart
      final Env env = DefaultEnv(modeTest: AppMode.qa); // o tu implementación
      final AppManager am = AppManager(env: env);
      ```
    - Si tu UI usaba `toastStream` directamente, migra a:
        - `textStream` (cuando solo necesitas texto), o
        - un `Stream<ToastMessage>` si manejas tipos enriquecidos.

## [3.4.0] - 2025-11-03

> Versión **acumulada** que integra las entregas **3.3.2** (flavors lógicos por `--dart-define`) y **3.3.1** (página y web de Política de Privacidad, y estructura legal unificada). No introduce cambios adicionales fuera de lo ya incluido.

### Added
- **Flavors lógicos por `--dart-define`:**
    - `lib/env/app_mode.dart`: `enum AppMode { dev, qa, prod }` + `parseAppMode(String)`.
    - `lib/env/env.dart`: `Env` base (extensible) con `mode`, `isQa`, `isProd`.
    - `lib/env/app_config_builder.dart`: `AppConfigBuilder.byMode(...)` para despachar `AppConfig` por entorno.
    - `lib/env/deferred_steps.dart`: `deferredStep(...)` para cargas diferidas en Onboarding (timeouts, manejo de error y *retry* con `Left/Right`).
    - **Exports** en `lib/jocaaguraarchetype.dart`.
    - **Doc:** `doc/env-doc.md` con:
        - Ejemplo Flutter de un solo archivo (contador + `AnyService` simulado).
        - Guía de ejecución por modo `--dart-define=APP_MODE=dev|qa|prod`.
        - Estrategia Android sugerida para ID/label por modo sin `productFlavors`.

### Changed
- **Env/Onboarding:** centralización de lectura de modo y mejoras para integrar Onboarding con imports diferidos.
- **Legal:** refactor a **estructura unificada** para centralizar contenidos y componentes.

### Removed
- `TermsAndConditionsProdPage` (reemplazada por la estructura legal unificada).

### Migration notes
- **No hay breaking changes.**
- En apps que usan el arquetipo:
    1. Extiende `Env` para tus variables (`class MyEnv extends Env { ... }`).
    2. Construye `AppConfig` con `AppConfigBuilder.byMode(mode: Env.mode, ...)`.
    3. Mueve inicializaciones pesadas al Onboarding con `deferredStep(...)`.
    4. Ejecuta por modo:
       ```bash
       flutter run --dart-define=APP_MODE=dev|qa|prod
       ```


## [3.3.2] - 2025-11-03
### Added
* **Flavors (logical-only) por `--dart-define`:**
    * `lib/env/app_mode.dart`: `enum AppMode { dev, qa, prod }` y `parseAppMode(String)`.
    * `lib/env/env.dart`: `Env` base mínima (extensible por proyecto) con `mode`, `isQa`, `isProd`.
    * `lib/env/app_config_builder.dart`: `AppConfigBuilder.byMode(...)` para despachar `AppConfig` por entorno.
    * `lib/env/deferred_steps.dart`: helper `deferredStep(...)` para **cargas diferidas** durante Onboarding (timeouts, manejo de error y retry vía `Left/Right`).
* **Exports** en `lib/jocaaguraarchetype.dart` para exponer las nuevas utilidades.
* **Documentación**: `doc/env-doc.md` con:
    * Ejemplo Flutter de un solo archivo (contador + `AnyService` simulado).
    * Guía de ejecución por modo `--dart-define=APP_MODE=dev|qa|prod`.
    * Sugerencia de estrategia Android para **ID/label** por modo sin productFlavors.

### Changed
* Estructura interna del paquete para centralizar lectura de modo y facilitar integración de Onboarding con imports diferidos.
### Notes (migración rápida)
* No hay breaking changes.
* En proyectos que usen el arquetipo:
    1. Extiende `Env` en la app para tus propias variables (`class MyEnv extends Env { ... }`).
    2. Construye `AppConfig` con `AppConfigBuilder.byMode(mode: Env.mode, ...)`.
    3. Mueve inicializaciones pesadas al Onboarding usando `deferredStep(...)`.
    4. Ejecuta por modo:
       ```bash
       flutter run --dart-define=APP_MODE=dev|qa|prod
       ```

## [3.3.1] - 2025-11-03

### Added
- **Privacy Policy (in-app):** `PrivacyPolicyPage.dart` para visualizar la política dentro de la app.
- **Web:** `web/privacy.html` como versión estática pública (mejora de cumplimiento, SEO y descubribilidad).
- **UI reutilizable (legal):** `SectionWidget`, `SubSectionWidget`, `PolicyTableWidget`, `InfoGridWidget` para maquetación clara y consistente.
- **Routing & Navegación:** registro de `PrivacyPolicyPage` en `legal_pages.dart` y entrada “Política de Privacidad” en el menú de usuario (`TermsMenuTileWidget`).

### Changed
- **Estructura legal unificada:** refactor de la sección legal para centralizar contenidos y componentes.

### Removed
- **`TermsAndConditionsProdPage`:** eliminada por redundante frente a la nueva estructura legal unificada.

### Notes
- Cambios **no rompientes**. Si tu app enlazaba a `TermsAndConditionsProdPage`, actualiza rutas/menús para apuntar a `PrivacyPolicyPage` o a `web/privacy.html` según corresponda.


## [3.3.0] - 2025-10-15

### Added
- **Typography – `TextThemeOverrides`:**
  - Clase **serializable** para definir/persistir overrides tipográficos (light/dark).
  - Serializa un subconjunto curado de `TextStyle`: `fontFamily`, `fontSize`, `fontWeight`, `letterSpacing`, `height`.
  - Igualdad/`hashCode` robustos e `immutability` vía `copyWith`.
  - Exportada desde `jocaaguraarchetype.dart`.
- **ThemeState:**
  - Nuevo campo `textOverrides` para personalizar `TextTheme` de forma **independiente** a colores (light/dark).
  - Soporte completo en `fromJson`, `toJson`, `copyWith`, `==`, `hashCode`.
- **Arquitectura reactiva de tema:**
  - **Contratos:** `ServiceThemeReact` (stream de JSON canónico), `GatewayThemeReact` (normaliza/valida), `RepositoryThemeReact` (mapea a `Stream<Either<ErrorItem, ThemeState>>`), y **use case** `WatchTheme`.
  - **Implementaciones:** `FakeServiceThemeReact` (auto-toggle configurable), `GatewayThemeReactImpl`, `RepositoryThemeReactImpl`.
  - **BLoC:** `BlocThemeReact` suscrito a `WatchTheme` para actualizaciones automáticas.
  - **Demo:** `main_reactive_demo.dart` mostrando service → gateway → repository → bloc → UI.
- **Docs & utilidades:**
  - Documentación y pruebas para `BuildThemeData` (derivación de `ColorScheme`, overrides, `TextTheme`, text scaling).

### Changed
- **BlocTheme / BlocThemeReact:**
  - `BlocThemeReact` ahora **hereda** de `BlocTheme` (el API imperativo se mantiene; el estado se alimenta desde el stream del repositorio).
  - `app_config.dart`: configuración por defecto actualizada a `BlocThemeReact` con `RepositoryThemeReactImpl` y servicio *fake*.
  - `jocaagura_app.dart`: `StreamBuilder` simplificado usando `am.theme.stateOrDefault`.
- **Separación de responsabilidades:**
  - `TextThemeOverrides` **excluye colores** (responsabilidad de `ThemeOverrides`/`ColorScheme`).

### Docs
- **ThemeState:** secciones nuevas (“Behavior”, “Contracts”, “Caveats”, “Functional example”), aclaraciones sobre formato HEX `#AARRGGBB`, compatibilidad ARGB int y exclusión de `createdAt` en igualdad.
- **ThemeOverrides / TextThemeOverrides:** DartDoc ampliado (serialización, `copyWith` con *clear flags*, *clamping* de `fontWeight`, ejemplos más completos).
- **Capa reactiva:** DartDocs detallados en todos los componentes; guía `docs/theme-doc.md` con arquitectura, cableado, uso y estrategia de pruebas.

### Tests
- **TextThemeOverrides:** *round-trip* JSON, igualdad, casos borde e integración con `ThemeOverrides`.
- **ThemeState:** casos para `textOverrides` (light+dark, solo light, nulo); convivencia con `ThemeOverrides`.
- **Capa reactiva:** `reactive_theme_watch_test.dart` valida `watch()` extremo a extremo (auto-toggle, normalización, manejo de errores, `TextThemeOverrides`).

### Dependencies
- **`jocaagura_domain` → `^1.31.0`** para soportar la arquitectura reactiva de temas.

### Migration notes
- Si persistes tema en JSON:
  - Añade/acepta el nuevo nodo `textOverrides` (opcional; *backward compatible*).
  - Mantén colores en `ThemeOverrides` y tipografías en `TextThemeOverrides` (sin mezclar responsabilidades).
- Para adoptar el flujo reactivo:
  - Usa `BlocThemeReact` + `WatchTheme` y un repositorio reactivo (`RepositoryThemeReactImpl`).
  - En UI, lee el estado con `am.theme.stateOrDefault` o suscríbete al BLoC.

> **Notas:** Cambio **no rompiente**. La arquitectura reactiva y `TextThemeOverrides` son opt-in y conviven con la configuración imperativa existente.

## [3.2.0] - 2025-09-10

### Added
- **JocaaguraApp:** widget de alto nivel con `AppManagerProvider` y factory `JocaaguraApp.dev()` para arranque rápido.
- **UtilsForTheme:** utilidades para parseo/formateo de colores y acceso JSON estricto.
- **Testing:** `FakeServiceTheme` para pruebas determinísticas de implementaciones de tema.

### Changed
- **PageRegistry / PageManager:** utilidades de rutas, políticas post-dispose, navegación nombrada y mayor estabilidad en hot reload.
- **Navegación:** `MyAppRouterDelegate` mejora la conciliación de removals y refuerza la inmutabilidad en los modelos de navegación.
- **Tema:**
  - `GatewayThemeImpl.normalize()` acepta semilla como `int` (ARGB32), `String` (HEX `#AARRGGBB`) o `Color` (persistencia interna como `int`).
  - JSON canónico en `ThemeState` y `ThemeOverrides`: colores en HEX mayúsculas `#AARRGGBB`; `fromJson` admite ARGB `int` legado pero normaliza en `toJson`.
  - `createdAt` (`DateTime?`) serializado en ISO8601 UTC cuando existe y excluido de `==`/`hashCode`.

### Docs
- DartDoc ampliado en **ServiceTheme**, **PageRegistry** y **PageManager**, con ejemplos autocontenidos.

### Tests
- Casos adicionales para `GatewayThemeImpl`, `ThemeUsecases` y `RepositoryThemeImpl` (incluye verificación de normalización HEX y propagación de errores).

### CI/CD
- Workflows actualizados para **commits firmados**, análisis estático y **publicación en pub.dev**.

> **Notas:** No hay cambios incompatibles. Si usas snapshots de JSON de tema en tests, podrían requerir actualización al formato HEX en mayúsculas.


## [3.1.4] - 2025-09-10

### Added
- **Testing:** `FakeServiceTheme` para pruebas determinísticas de `ServiceTheme` (usado en `service_theme_test.dart`).

### Changed
- **GatewayThemeImpl:** `normalize()` ahora acepta semilla como `int` (ARGB32), `String` (HEX `#AARRGGBB`) o `Color`. Se persiste internamente como `int`.
- **Serialización de tema:** `ThemeState`/`ThemeOverrides` emiten JSON canónico:
  - Colores en HEX `#AARRGGBB` (mayúsculas).
  - `fromJson` acepta ints ARGB legados, pero `toJson` normaliza a HEX.
  - `createdAt` es `DateTime?` y se serializa en ISO8601 UTC si existe; se ignora en `==`/`hashCode`.
- **Estructura:** `ThemeOverrides` y `ThemePatch` movidos a archivos propios (`theme_overrides.dart`, `theme_patch.dart`).
- **Utilidades:** `UtilsForTheme` para parseo/formateo de color y acceso JSON estricto.

### Fixed
- **ThemePatch.applyOn:** maneja `textScale` no finito y cae de forma segura al valor base.

### Docs
- **ServiceTheme:** DartDoc ampliado (contratos de pureza, idempotencia, pre/post-condiciones).

### Tests
- **GatewayThemeImpl:** casos para entradas en HEX y `Color`.
- **ThemeUsecases:** pruebas de propagación de errores (read/write), verificación de HEX canónico en `ThemeState.toJson()` y fallback a defaults en `ERR_NOT_FOUND`.
- **RepositoryThemeImpl:** corrección de nombre de archivo de pruebas  
  `repository_teme_impl_test.dart` → `repository_theme_impl_test.dart`.

### CI
- **Workflow:** `validate_commits_and_lints.yaml` ignora pushes a `master` y `develop` (ramas protegidas con merge controlado).

> **Notas:** No hay cambios incompatibles. La salida JSON ahora es canónica; si tienes snapshots de tests sobre JSON de tema, puede que requieran actualizarse al formato HEX en mayúsculas.

## [3.1.3] - 2025-09-10

### Added
- **JocaaguraApp** (nuevo widget de alto nivel)
  - API pública *stateless* con *shell* interno stateful para estabilidad del router.
  - `JocaaguraApp.dev()` para bootstrapping rápido (propiedad del `AppManager` por defecto).
  - `AppManagerProvider` en la raíz y *wiring* de `MaterialApp.router`.
  - Ejemplo mínimo de navegación (3 páginas) y documentación integrada.
- **PageRegistry**
  - Documentación exhaustiva y utilidades de 404/redirect.
  - `toPage()` con claves canónicas estables y soporte de `DialogPage`.
- **PageManager**
  - **ModulePostDisposePolicy** para controlar el comportamiento *post-dispose*:
    - `throwStateError` (estricto).
    - `returnLastSnapshotNoop` (tolerante).
  - Nuevos helpers y métodos de navegación nombrada (`pushDistinctTopNamed`, `pushOnceNamed`, etc.).
- **CI**
  - Workflow `validate_commits_and_lints.yaml` (commits firmados, lints, format, doctor).
- **Example**
  - Consolidación en `example/lib/main.dart` y simplificación del arquetipo de demo.

### Changed
- **MyAppRouterDelegate**
  - Lógica de `pop` y conciliación de removals refinada para distinguir cambios del modelo vs. gestos del `Navigator`.
  - `update()` para *hot reload* / cambios dinámicos de `PageManager`/`PageRegistry` sin recrear el delegate.
  - Sincronización inicial protegida con `_navigatorSyncedOnce` para evitar reacciones prematuras.
- **JocaaguraApp / Lifecycle**
  - El *ownership* del `AppManager` se respeta mediante `ownsManager`.
  - **Importante:** el `dispose()` del `AppManager` se **difiere** al cierre real de la app (p. ej. `AppLifecycleState.detached`) para evitar matar BLoCs en desmontajes no definitivos (hot reload, reparents, tests).
- **PageModel / NavStackModel**
  - Inmutabilidad reforzada (listas/mapas envueltos como unmodifiable).
  - Hash/igualdad más estables y documentación modernizada.

### Fixed
- Cadena de rutas: se preserva correctamente `PageModel.name` en múltiples iteraciones (v1/v2/v3).
- `setNewRoutePath`: limpieza correcta de historial al establecer una nueva ruta.
- Eliminados *pops* fantasma durante el primer *build* del `Navigator` gracias a la sincronización diferida.

### Docs & Tests
- DartDoc ampliado para `MyAppRouterDelegate`, `PageRegistry` y `PageManager`, con ejemplos autocontenidos.
- Cobertura de pruebas ampliada (post-dispose policy, títulos, historial, conciliación de removals, hooks de delegate).

### Deprecations
- **projectorMode**: el modo “proyector/top-only” queda **desaconsejado** y no se expone desde `JocaaguraApp` (el delegate trabaja con **stack completo**). Para flujos de “pantalla única”, usar navegación por `replaceTop*`.

---

**Notas de migración**
- Si dependías de “proyector”, migra a **stack completo** y usa `replaceTop*` para transiciones tipo shell.
- En tests que reconstruyen el árbol varias veces, si administras el `AppManager` externamente, dispónlo explícitamente en `tearDown()`.

**Autores**
- @Albert J. Jiménez P. (commits y refactors principales).


## [3.1.2] - 2025-09-08

### Refactor
- **SessionNavCoordinator**: improved robustness and testability.
    - Added `_prevTopFromStackEvent` tracking to better handle user navigation intents.
    - Introduced `canApplyGoHome` predicate to centralize the conditions for (C) → *authed on login → go home*.
    - Strengthened idempotency checks for login/home redirections.
    - More resilient fallbacks when `BlocSession` or `PageManager` are already disposed.

### Tests
- Expanded coverage for session-aware navigation flows (unauth → login, auth → restore, refreshing, logout, etc.).
- Verified compatibility with alternative `pageEquals` strategies (by name, by route).
- Documented and temporarily disabled two failing tests related to **intention handling** (`prevTop` / `canApplyGoHome`).  
  These are not in use yet and will be fully debugged in a future iteration.  
  → See TODOs in test file and upcoming issue *“Depurar manejo de intenciones en SessionNavCoordinator”*.

### Notes
- Session management is confirmed to work as expected across supported flows.
- The **intention management** code path is scaffolded but not yet active in production use.


## [3.1.1] - 2025-09-07

### Refactor
- Consolidated all example files into a single `example/lib/main.dart` for a minimal, self-contained demo.
- Simplified `RepositoryThemeImpl` and `GatewayThemeImpl` to use `const DefaultErrorMapper()`.

### CI
- Added GitHub Actions workflow `validate_commits_and_lints.yaml`:
    - Verifies signed commits.
    - Sets up Flutter and runs `flutter doctor`.
    - Runs `flutter pub get` for all pubspecs.
    - Disallows `dependency_overrides` in pubspec.yaml.
    - Enforces formatting with `dart format`.
    - Runs static analysis with `dart analyze --fatal-infos --fatal-warnings`.

### Chore
- Bumped `jocaagura_domain` dependency to `^1.26.0`.
- Updated package description in `pubspec.yaml` to comply with pub.dev scoring guidelines.

---

✅ This patch release simplifies the example app structure, strengthens CI with commit and lint validations, and ensures alignment with the latest `jocaagura_domain` release.


## [3.1.0] - 2025-09-03
### Added
- **AppConfig**
    - Nuevo método `T requireFirstModule<T>()` que expone el primer `BlocModule` encontrado en `blocModuleList`.
    - Nuevo método `T requireModuleByKey<T>(String key)` que devuelve el `BlocModule` correspondiente a la `key` establecida, validando tipo.
    - Ambos métodos lanzan error si no encuentran el módulo, asegurando integridad en fase de desarrollo.

- **AppManager**
    - Exposición de los métodos `requireFirstModule<T>()` y `requireModuleByKey<T>(String key)` para centralizar el acceso a módulos desde el manager.

- **Tests**
    - Se añadieron pruebas unitarias para validar el comportamiento de los nuevos métodos tanto en `AppConfig` como en `AppManager`.
- **AppManager**
    - Nuevos métodos de navegación basados en `PageModel`:
        - `goToModel(PageModel model)`
        - `pushModel(PageModel model, {bool allowDuplicate = true})`
        - `pushOnceModel(PageModel model)`
        - `replaceTopModel(PageModel model, {bool allowNoop = false})`
    - Estos métodos complementan la navegación existente por `String`, permitiendo aprovechar directamente los `PageModel` definidos por cada página.

### Changed
- Ajuste de la suite de pruebas para incluir validaciones de errores al no encontrar módulos en `blocModuleList`.
- Suite de pruebas ampliada para validar la nueva API de navegación en `AppManager`.
- Documentación (`DartDoc`) actualizada con ejemplos de uso de los nuevos métodos.

## [3.0.0] - 2025-08-28
### ⚠️ Breaking Changes
- Se eliminó la dependencia de `jocaagura_domain` y se ha vuelto a implementar la lógica de negocio dentro del paquete.
- Se ha eliminado el `BlocSession` y `BlocConnectivity`, ya que ahora se manejan directamente desde `AppManager`.
- Se ha eliminado el `ServiceSession` y `ServiceConnectivity`, ya que ahora se manejan directamente desde `AppManager`.
- Se ha eliminado el `ServiceSessionPlus`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `ServiceConnectivityPlus`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `FakeSessionProvider`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `FakeConnectivityProvider`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `FakeProvider`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `BlocUserNotifications`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `BlocCounter`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `BlocCounterPlus`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `BlocCounterProvider`, ya que ahora se maneja directamente desde `AppManager`.
- Se ha eliminado el `BlocCounterPlusProvider`, ya que ahora se maneja directamente desde `AppManager`.
- Ahora la libreria se puede utilizar como jocaaguraarchetype.
- Se expone la sublibreria `jocaaguraarchetiped_domain` para facilitar la integración con jocaagura_domain.
- Ahora los archivos cumplen con el formato part of `jocaaguraarchetype` para una mejor organización y claridad.

#### Added

* **README (Quick start):** ejemplo mínimo con `JocaaguraApp.dev`, `PageRegistry` y `OnboardingPage`.
* **DartDoc con ejemplos** para 13 módulos clave (Theme Gateway/Repo/Service, páginas base, utils de color, blueprint widgets, etc.).
* **Plantilla de issues** inicial (`plantilla de issues.txt`) para estandarizar reportes y tareas.
* **Guía inicial de tema** (docs): “Configuración de Tema con JocaaguraArchetype” (cómo seed, M3, textScale, presets).

#### Changed

* **Alcance aclarado:** el arquetipo se centra en *UI Shell* y *navegación*; lo transversal vive en `jocaagura_domain` (aviso en README).
* **Ejemplos y descripciones** de componentes responsive y `PageBuilder` (intención y uso típico).

#### Deprecated

* *N/A* (si en este ciclo anotamos alias/contratos antiguos del menú como `@Deprecated`, documentar aquí y planificar remoción para `1.28.0`).

#### CI/CD

* **Documentadas** las rutas de workflows recomendados para PRs a `develop` y `master` (validate PR).
* **Rama `master`:** consolidado el flujo de automatización/documentación de publicación.
* **Commits firmados:** guía para configurar firma del bot/miembros del repo.
* **CodeQL:** lineamientos para ejecución en `develop` y `master`.

## [2.0.2] - 2025-07-27

### 🔒 Resolved master conflicts

## [2.0.1] - 2025-07-27

### 🔒 Congelación de `pubspec.yaml`

Esta versión congela el archivo `pubspec.yaml` como parte del proceso de migración de lógica de negocio hacia el paquete [`jocaagura_domain`](https://pub.dev/packages/jocaagura_domain), a partir de su versión `1.21.2`.
**⚠️ Importante:**  
No se recibirán actualizaciones ni nuevas dependencias en este paquete hasta que la migración completa esté finalizada. Esto garantiza estabilidad durante el refactor estructural y evita conflictos en entornos de integración continua.

---

## [2.0.0] - 2025-07-27

### ⚠️ Breaking Changes

- Se removió la implementación interna de `ServiceSession` y `ServiceConnectivity`.
- Se introdujo `service_session_plus.dart`, que ahora debe ser implementado desde la app o inyectado desde `jocaagura_domain`.
- `bloc_session.dart` y `bloc_connectivity.dart` fueron actualizados para depender de las nuevas abstracciones definidas en `jocaagura_domain`.
- El paquete deja de funcionar de forma independiente. Ahora **requiere tener configurado `jocaagura_domain`** para su correcto funcionamiento.

### 💡 Razonamiento del cambio

Este cambio mayor responde a una estrategia de consolidación de herramientas transversales dentro del paquete [`jocaagura_domain`](https://pub.dev/packages/jocaagura_domain). Centralizar los servicios compartidos y sus contratos:

- Simplifica el mantenimiento y evolución de la arquitectura.
- Evita colisiones con paquetes externos o implementaciones personalizadas.
- Permite que cada app tenga control sobre la forma en que maneja sesiones, conectividad y navegación.

### 📌 Migración necesaria

1. Agrega `jocaagura_domain` como dependencia en tu `pubspec.yaml`.
2. Implementa tu propia versión de `ServiceSession` y `ServiceConnectivity` acorde a tus necesidades.
3. Asegúrate de configurar correctamente los blocs desde `AppManager`, inyectando las implementaciones deseadas.

### 📁 Otros cambios

- Se reorganizó el código para reflejar mejor la separación entre `blocs`, `services`, `ui` y `utils`.
- Mejora de documentación interna para los nuevos servicios.

---

> ⚠️ Este paquete podría ser deprecado en el futuro. Se recomienda utilizar directamente `jocaagura_domain` como punto de entrada para la configuración de servicios compartidos y lógica transversal.



## [1.5.2] - 2025-01-16

### Improved
- Enhanced the `publish.yml` workflow to accommodate the Google environment and GitHub Actions, ensuring seamless package publishing.

## [1.5.1] - 2024-01-16

### Updated
- Updated `codeql.yml` to version 3 due to the deprecation of version 2 announced by GitHub, ensuring proper execution of the scheduled code analysis cron jobs.

### Added
- Extracted the list of languages used by the CodeQL workflow into a GitHub secret (`secrets.CODEQL_LANGUAGES`) for a more dynamic and efficient configuration.

## [1.5.0] - 2025-01-16

### Added
- CI/CD configuration for the `develop` branch.
- Integration of CodeQL for code quality analysis.
- Automation of commit signing using a bot.
- Fixed dates in the changelog.


## [1.4.5] - 2024-01-15

### Added
- Integrated `validate_pr` configuration to include the `master` branch, ensuring compliance with PR validation rules.
- Added `publish.yml` to the `.github/workflows` directory, enabling automatic publishing to `pub.dev` upon merging into `master`.

### Updated
- Extracted bot credentials (`name` and `email`) into GitHub Secrets (`secrets.BOT_NAME` and `secrets.BOT_EMAIL`) to enhance security and prevent exposure.


## [1.4.4] - 2025-01-10

### Updated
- Updated `codeql.yaml` to enforce GitHub for making Code quality analysis.
### Added
- Improved workflow traceability with Code Quality analysis support using CodeQl from github.

## [1.4.3] - 2025-01-08

### Updated
- Updated `validate_pr.yaml` to enforce GitHub bot signatures for new protection rules in PR merging.
### Added
- Improved workflow traceability with snapshot support for key date-specific workflows.

## [1.4.2] - 2024-12-30
### Updated
- Changed deprecated values into 


## [1.4.1] - 2024-12-30
### Updated
- Changelog Translation: The changelog has been translated into English for publication on pub.dev.
- Pubspec.yaml: Adjusted to align with the latest version of the jocaagura_domain package, ensuring compatibility and consistency.
### Added
- Dartdoc Documentation: Comprehensive documentation has been added for all classes using the Dartdoc format, providing detailed explanations and examples for developers.
### Improved
- Test Coverage: Expanded the unit test coverage across the package to enhance reliability and ensure higher quality of the codebase.

## [1.4.0] - 2024-05-19
### Added
- Implemented a `Debouncer` in `BlocUserNotifications` to manage how and when the toast messages are displayed uniformly.
- Added `ShowToastPage` in the example to demonstrate the changes on-screen.

### Changed
- Updated `showToast` to use the `Debouncer`, ensuring the message updates properly and stays visible for the defined duration.
- Updated `IndexApp` to allow access or visualization of the `ShowToastPage`.

### Fixed
- Adjusted unit tests to reflect the new scope of `BlocUserNotifications` with the debouncer.
- Corrected capitalization consistency in change sections to maintain uniformity in the document.

## [1.3.1] - 2024-05-13
### Fixed
- Fixed the conditional logic to display the button only when the value is greater than 1.

## [1.3.0] - 2024-05-01
### Changed
- Removed the export of `jocaagura_domain` from the root of the package to clean up the import structure.
- Removed internal invocation of the `jocaagura_archetype` package to avoid circular references and improve modularity.

### Fixed
- Increased test coverage in `FakeProvider` to ensure better validation and reliability of simulated functionalities.

## [1.2.1] - 2024-04-25 (fix)
- Documentation updates to reflect changes and improvements in the modules.
- Fixed various minor issues detected by `dart fix`.

## [1.2.0] - 2024-04-20
### Added
- Added `BlocConnectivity` module with `ConnectivityProvider` and `InternetProvider` to manage connectivity state.

## [1.1.0] - 2024-04-15
### Added
- Added `bloc_session`, `service_session`, and `provider_session` for session management.
- Added `fake_session_provider` to simulate session initiation, facilitating testing and development.

### Fixed
- Fixed warnings and information in `bloc_counter` and `second_app_counter` detected by static code analysis.

## [0.0.1] - 2024-04-10
- Initial Changelog with the current version of modules.
