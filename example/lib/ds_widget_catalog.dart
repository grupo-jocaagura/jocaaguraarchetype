import 'dart:async';

import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

part 'ds_action_button_catalog.dart';
part 'ds_autocomplete_input_catalog.dart';
part 'ds_checkbox_field_catalog.dart';
part 'ds_chips_select_catalog.dart';
part 'ds_date_input_catalog.dart';
part 'ds_date_range_input_catalog.dart';
part 'ds_dropdown_button_catalog.dart';
part 'ds_email_input_catalog.dart';
part 'ds_feedback_catalog.dart';
part 'ds_form_actions_catalog.dart';
part 'ds_form_stepper_catalog.dart';
part 'ds_number_input_catalog.dart';
part 'ds_password_input_catalog.dart';
part 'ds_radio_group_field_catalog.dart';
part 'ds_select_input_catalog.dart';
part 'ds_swipe_deck_catalog.dart';
part 'ds_switch_field_catalog.dart';
part 'ds_text_input_catalog.dart';
part 'ds_time_input_catalog.dart';
part 'ds_item_family_catalog.dart';
part 'ds_icon_button_catalog.dart';

/// Local documentation and executable previews share the same stable IDs.
class DsWidgetCatalogEntry {
  const DsWidgetCatalogEntry({
    required this.anatomy,
    required this.family,
    required this.snippet,
    required this.preview,
  });

  final ModelDsComponentAnatomy anatomy;
  final String family;
  final String snippet;
  final GalleryPreviewBuilder preview;

  ModelDsGalleryPageEntry toPage() => ModelDsGalleryPageEntry(
    id: anatomy.id,
    title: anatomy.name,
    section: family,
    description: anatomy.description,
    builder:
        (BuildContext context, BlocGallery bloc, ModelDsGalleryState state) {
          return DesignSystemGalleryPage(
            anatomy: anatomy,
            designSystem: state.designSystem,
            previewBuilder: (BuildContext context) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  preview(context),
                  SizedBox(height: context.dsTokens.spacing),
                  const Text('Usage'),
                  SelectableText(snippet),
                ],
              ),
            ),
          );
        },
  );
}

ModelDsComponentAnatomy _anatomy(
  String id,
  String name,
  String description,
  List<String> rules,
  List<String> tokens, {
  List<ModelDsComponentSlot>? slots,
}) => ModelDsComponentAnatomy(
  id: id,
  name: name,
  description: description,
  tags: const <String>['public-api', 'widget'],
  status: ModelDsComponentStatusEnum.stable,
  platforms: ModelDsComponentPlatformEnum.values,
  urlDetailedInfo: 'doc/ds-widget-index.md#$id',
  slots:
      slots ??
      <ModelDsComponentSlot>[
        ModelDsComponentSlot(
          name: 'Content',
          role: description,
          rules: rules,
          tokensUsed: tokens,
        ),
      ],
);

/// Public additions; existing surfaces and interaction states use built-in pages.
final List<DsWidgetCatalogEntry> dsWidgetCatalog = <DsWidgetCatalogEntry>[
  ..._itemFamilyEntries,
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.icon',
      'DsIconWidget',
      'Passive icons: decorative, informational and explicit appearance.',
      <String>[
        'Appearance priority: explicit, inherited IconTheme, then DS/theme.',
        'Size must be finite and positive.',
        'A nonblank semanticLabel exposes one image node. No input handling.',
      ],
      <String>['spacing', 'iconTheme', 'colorScheme.onSurface'],
    ),
    family: 'Icons',
    snippet:
        "const DsIconWidget(icon: Icons.info, semanticLabel: 'Information')",
    preview: _iconPreview,
  ),
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.star',
      'DsStarWidget',
      'Passive star with a circular fill edge and a continuous outline.',
      <String>[
        'Fill progresses from left to right between 0 and 1.',
        'Use DS colors unless the product needs a custom palette.',
        'Provide a semanticLabel only when the star conveys information.',
      ],
      <String>[
        'semantic.warningContainer',
        'semantic.warning',
        'colorScheme.primary',
        'colorScheme.onPrimary',
        'colorScheme.onSurface',
        'colorScheme.shadow',
      ],
    ),
    family: 'Icons',
    snippet: "const DsStarWidget(fill: 0.5, semanticLabel: 'Media estrella')",
    preview: _starPreview,
  ),
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.group_star',
      'DsGroupStarWidget',
      'A single row of stars showing progress towards a goal.',
      <String>[
        'Completion fills stars from left to right, with one partial star at most.',
        'The frame scales the stars, spacing and content padding together.',
        'Opt into motion with animate. Decreases drain without a turn.',
        'Use a single accessible label for the entire row.',
      ],
      <String>[
        'DsStarWidget.defaultSize',
        'DsGroupStarWidget.defaultSpacing',
        'DsGroupStarWidget.defaultContentPadding',
      ],
    ),
    family: 'Icons',
    snippet: 'const DsGroupStarWidget(\n  starCount: 5, completion: 0.9, animate: true,\n)',
    preview: _groupStarPreview,
  ),
  _iconButtonEntry,
  _actionButtonEntry(primary: true),
  _actionButtonEntry(primary: false),
  _dropdownButtonEntry,
  _selectInputEntry,
  _radioGroupFieldEntry,
  _chipsSelectEntry,
  _checkboxFieldEntry,
  _switchFieldEntry,
  _textInputEntry,
  _autocompleteInputEntry,
  _passwordInputEntry,
  _emailInputEntry,
  _numberInputEntry,
  _dateInputEntry,
  _dateRangeInputEntry,
  _timeInputEntry,
  _formStepperEntry,
  _formActionsEntry,
  ..._feedbackEntries,
  _swipeDeckEntry,
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.text_responsive',
      'TextResponsiveWidget',
      'Reexported text_responsive widget: fits text inside bounded space.',
      _textRules,
      <String>['textTheme', 'DefaultTextStyle', 'MediaQuery.textScaler'],
    ),
    family: 'Responsive typography (reexported)',
    snippet:
        'SizedBox(width: 180, height: 48, child: TextResponsiveWidget(\n'
        "  child: Text('A long responsive heading', maxLines: 1)))",
    preview: (BuildContext context) => SizedBox(
      height: 48,
      child: TextResponsiveWidget(
        child: Text(
          'A long responsive heading',
          maxLines: 1,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    ),
  ),
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.paragraph_text',
      'ParagraphTextWidget',
      'Reexported paragraph text with an explicit line budget.',
      _textRules,
      <String>['textTheme.bodyMedium', 'MediaQuery.textScaler'],
    ),
    family: 'Responsive typography (reexported)',
    snippet:
        'const SizedBox(height: 80, child: ParagraphTextWidget(\n'
        "  'A paragraph that adapts to its available space.', maxLines: 3))",
    preview: (BuildContext context) => SizedBox(
      height: 80,
      child: ParagraphTextWidget(
        'A paragraph that adapts to its available space. '
        'The theme supplies typography in both light and dark previews.',
        maxLines: 3,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ),
  ),
  DsWidgetCatalogEntry(
    anatomy: _anatomy(
      'ds.widget.inline_text',
      'InlineTextWidget',
      'Reexported compact responsive label.',
      _textRules,
      <String>['textTheme.labelLarge', 'MediaQuery.textScaler'],
    ),
    family: 'Responsive typography (reexported)',
    snippet:
        "const SizedBox(height: 32, child: InlineTextWidget('Compact label'))",
    preview: (BuildContext context) => SizedBox(
      height: 32,
      child: InlineTextWidget(
        'Compact label',
        style: Theme.of(context).textTheme.labelLarge,
      ),
    ),
  ),
];

const Color _jugosoOutline = Color(0xFF043C98);
const Color _jugosoHighlight = Color(0xF2FFFCE0);
const Color _jugosoShadow = Color(0x47051F57);
const RadialGradient _jugosoFill = RadialGradient(
  center: DsStarWidget.defaultGradientCenter,
  radius: DsStarWidget.defaultGradientRadius,
  colors: <Color>[
    Color(0xFFFFF280),
    Color(0xFFFFCF09),
    Color(0xFFFFBF00),
    Color(0xFFFFA300),
    Color(0xFFF99000),
    Color(0xFFE97800),
  ],
  stops: <double>[0, 0.45, 0.665, 0.675, 0.9, 1],
);

Widget _groupStarPreview(BuildContext context) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const _GroupStarDemo(),
      SizedBox(height: context.dsTokens.spacingLg),
      const Text('Referencia estática · Jugoso'),
      for (final double fraction in <double>[1, 0.9])
        DsGroupStarWidget(
          starCount: 5,
          completion: fraction,
          size: const Size(248, 72),
          fillGradient: _jugosoFill,
          outlineColor: _jugosoOutline,
          highlightColor: _jugosoHighlight,
          shadowColor: _jugosoShadow,
          semanticLabel: 'Cumplimiento del ${(fraction * 100).round()} %',
        ),
      SizedBox(height: context.dsTokens.spacingSm),
      const Text('Paleta del DS · 3 estrellas sin márgenes'),
      SizedBox(height: context.dsTokens.spacingSm),
      const DsGroupStarWidget(
        starCount: 3,
        completion: 0.5,
        size: Size(120, 36),
        contentPadding: EdgeInsets.zero,
        semanticLabel: 'Cumplimiento del 50 %',
      ),
    ],
  );
}

class _GroupStarDemo extends StatefulWidget {
  const _GroupStarDemo();

  @override
  State<_GroupStarDemo> createState() => _GroupStarDemoState();
}

class _GroupStarDemoState extends State<_GroupStarDemo> {
  double _target = 0.9;
  double? _drag;
  bool _animate = true;
  int _replay = 0;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Cumplimiento · ${((_drag ?? _target) * 100).round()} %',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          DsGroupStarWidget(
            key: ValueKey<int>(_replay),
            starCount: 5,
            completion: _target,
            animate: _animate,
            size: const Size(310, 90),
            fillGradient: _jugosoFill,
            outlineColor: _jugosoOutline,
            highlightColor: _jugosoHighlight,
            shadowColor: _jugosoShadow,
            semanticLabel: 'Cumplimiento del ${(_target * 100).round()} %',
          ),
          Slider(
            value: _drag ?? _target,
            divisions: 100,
            onChanged: (double value) => setState(() => _drag = value),
            onChangeEnd: (double value) => setState(() {
              _target = value;
              _drag = null;
            }),
          ),
          if (reduced)
            const Text('Movimiento reducido activado en el sistema.')
          else
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: context.dsTokens.spacingSm,
              children: <Widget>[
                Switch(
                  value: _animate,
                  onChanged: (bool value) => setState(() => _animate = value),
                ),
                const Text('Animar'),
                TextButton.icon(
                  icon: const Icon(Icons.replay),
                  label: const Text('Repetir'),
                  onPressed: _animate && _target > 0
                      ? () => setState(() => _replay++)
                      : null,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

Widget _starPreview(BuildContext context) {
  final ModelDsExtendedTokens tokens = context.dsTokens;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const Text('Paleta del DS'),
      SizedBox(height: tokens.spacingSm),
      Wrap(
        spacing: tokens.spacingSm,
        runSpacing: tokens.spacingSm,
        children: <Widget>[
          for (final double fill in <double>[0, 0.25, 0.5, 0.75, 1])
            DsStarWidget(
              fill: fill,
              semanticLabel: '${(fill * 100).round()} %',
            ),
        ],
      ),
      SizedBox(height: tokens.spacingLg),
      const Text('Paleta personalizada · Jugoso'),
      SizedBox(height: tokens.spacingSm),
      Wrap(
        spacing: tokens.spacingSm,
        runSpacing: tokens.spacingSm,
        children: <Widget>[
          for (final double fill in <double>[0, 0.25, 0.5, 0.75, 1])
            DsStarWidget(
              fill: fill,
              size: DsStarWidget.defaultSize * 3,
              semanticLabel: '${(fill * 100).round()} %',
              outlineColor: _jugosoOutline,
              highlightColor: _jugosoHighlight,
              shadowColor: _jugosoShadow,
              fillGradient: _jugosoFill,
            ),
        ],
      ),
    ],
  );
}

Widget _iconPreview(BuildContext context) {
  final ModelDsExtendedTokens tokens = context.dsTokens;
  final ThemeData theme = Theme.of(context);
  return IconTheme(
    data: IconTheme.of(context).copyWith(size: tokens.spacingXl),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _IconPreviewCase(
          label: 'Decorativo',
          icon: DsIconWidget(icon: Icons.star),
        ),
        SizedBox(height: tokens.spacingLg),
        const _IconPreviewCase(
          label: 'Informativo',
          icon: DsIconWidget(icon: Icons.info, semanticLabel: 'Información'),
        ),
        SizedBox(height: tokens.spacingLg),
        _IconPreviewCase(
          label: 'Tamaño y color explícitos',
          icon: DsIconWidget(
            icon: Icons.favorite,
            size: tokens.spacingXXl,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    ),
  );
}

class _IconPreviewCase extends StatelessWidget {
  const _IconPreviewCase({required this.label, required this.icon});

  final String label;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final ModelDsExtendedTokens tokens = context.dsTokens;
    final Widget caption = Text(
      label,
      style: Theme.of(context).textTheme.labelLarge,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < tokens.spacingXXl * 3) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              icon,
              SizedBox(height: tokens.spacingSm),
              caption,
            ],
          );
        }
        return Row(
          children: <Widget>[
            SizedBox(
              width: tokens.spacingXXl,
              child: Center(child: icon),
            ),
            SizedBox(width: tokens.spacing),
            Expanded(child: caption),
          ],
        );
      },
    );
  }
}

const List<String> _textRules = <String>[
  'Provide bounded space and an appropriate line budget.',
  'At the effective minimum the text can still overflow; reserve enough space.',
  'Explicit overflow and WidgetSpan delegate layout to Flutter without shrinking.',
  'Preserve reading direction, accessibility labels and user text scaling.',
];
