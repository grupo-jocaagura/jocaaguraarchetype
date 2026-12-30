part of 'ds_widget_catalog.dart';

final DsWidgetCatalogEntry _swipeDeckEntry = DsWidgetCatalogEntry(
  anatomy: _anatomy(
    'ds.widget.swipe_deck',
    'DsSwipeDeckWidget',
    'A circular or finite deck with tap, swipe and controller navigation.',
    const <String>[
      'Give the deck a common size and leave room above it for previews.',
      'Both swipe directions advance. The outgoing widget follows the gesture.',
      'Only the front widget accepts input. Its own controls keep their taps.',
      'Use onChanged for the index or onAction for the cause and both indices.',
      'Set loop to false to receive onCompleted after the last action.',
    ],
    const <String>['animationDuration'],
  ),
  family: 'Navigation',
  snippet: r'''
DsSwipeDeckWidget(
  children: pages,
  onAction: (DsSwipeDeckEvent event) {
    debugPrint('${event.action}: ${event.previousIndex} → ${event.currentIndex}');
  },
)''',
  preview: (BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ModelDsExtendedTokens tokens = context.dsTokens;
    Widget card(Color background, Color foreground, IconData icon) {
      return Material(
        color: background,
        borderRadius: BorderRadius.circular(tokens.borderRadiusLg),
        child: Center(
          child: DsIconWidget(icon: icon, color: foreground),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingLg),
      child: SizedBox(
        height: 128,
        child: DsSwipeDeckWidget(
          children: <Widget>[
            card(
              colors.primaryContainer,
              colors.onPrimaryContainer,
              Icons.star,
            ),
            card(
              colors.secondaryContainer,
              colors.onSecondaryContainer,
              Icons.favorite,
            ),
            card(
              colors.tertiaryContainer,
              colors.onTertiaryContainer,
              Icons.icecream,
            ),
          ],
        ),
      ),
    );
  },
);
