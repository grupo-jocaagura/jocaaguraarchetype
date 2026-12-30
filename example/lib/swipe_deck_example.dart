import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: defaultModelDesignSystem().toThemeData(brightness: Brightness.light),
    home: const SwipeDeckExample(),
  ),
);

class SwipeDeckExample extends StatefulWidget {
  const SwipeDeckExample({super.key});

  @override
  State<SwipeDeckExample> createState() => _SwipeDeckExampleState();
}

class _SwipeDeckExampleState extends State<SwipeDeckExample> {
  final DsSwipeDeckController _deck = DsSwipeDeckController();
  DsSwipeDeckEvent? _lastEvent;
  bool _favorite = false;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int index = _lastEvent?.currentIndex ?? 0;
    final List<Widget> pages = <Widget>[
      _surface(
        const Color(0xff92e5fa),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.water_drop, size: 96),
            Text('Océano Azul', style: text.headlineMedium),
            const Text('Soda italiana de mora azul'),
            DsIconButtonWidget(
              icon: Icons.favorite_border,
              selectedIcon: Icons.favorite,
              state: ModelInteractiveState(isSelected: _favorite),
              semanticLabel: _favorite
                  ? 'Quitar de favoritos'
                  : 'Guardar en favoritos',
              onPressed: () => setState(() => _favorite = !_favorite),
            ),
          ],
        ),
      ),
      _surface(
        const Color(0xffe8ccff),
        Text(
          '2 × 1\nen bebidas',
          style: text.displaySmall,
          textAlign: TextAlign.center,
        ),
      ),
      _surface(
        const Color(0xffffdb97),
        const Icon(Icons.icecream, size: 120, semanticLabel: 'Helados'),
      ),
      _surface(
        const Color(0xffb7f1ce),
        const ListTile(
          leading: Icon(Icons.schedule),
          title: Text('Horario de hoy'),
          subtitle: Text('10 a. m. a 7 p. m.'),
        ),
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: SizedBox(
              width: 336,
              child: Column(
                children: <Widget>[
                  AspectRatio(
                    aspectRatio: 336 / 396,
                    child: DsSwipeDeckWidget(
                      controller: _deck,
                      onAction: (DsSwipeDeckEvent event) =>
                          setState(() => _lastEvent = event),
                      children: pages,
                    ),
                  ),
                  _DeckPager(
                    count: pages.length,
                    current: index,
                    onSelected: _deck.animateTo,
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    children: <Widget>[
                      Text(
                        '${index + 1} de ${pages.length}',
                        style: text.titleMedium,
                      ),
                      DsPrimaryButtonWidget(
                        label: 'Siguiente',
                        icon: Icons.chevron_right,
                        onPressed: _deck.next,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(switch (_lastEvent?.action) {
                    null => 'Toca la ficha o desliza hacia un lado.',
                    DsSwipeDeckAction.swipeLeft =>
                      'Deslizaste hacia la izquierda',
                    DsSwipeDeckAction.swipeRight =>
                      'Deslizaste hacia la derecha',
                    DsSwipeDeckAction.tap => 'Tocaste la ficha',
                    DsSwipeDeckAction.programmatic =>
                      'Avance desde el control externo',
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _surface(Color color, Widget content) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(30),
      child: Center(child: content),
    );
  }
}

/// The indicator belongs to this screen. The deck only reports transitions.
class _DeckPager extends StatelessWidget {
  const _DeckPager({
    required this.count,
    required this.current,
    required this.onSelected,
  });

  final int count;
  final int current;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ModelDsExtendedTokens tokens =
        theme.extension<DsExtendedTokensExtension>()?.tokens ??
        const ModelDsExtendedTokens();
    return Wrap(
      alignment: WrapAlignment.center,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == current,
            label: 'Ficha ${i + 1} de $count',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onSelected(i),
              child: SizedBox.square(
                dimension: kMinInteractiveDimension,
                child: Center(
                  child: AnimatedContainer(
                    duration: tokens.animationDurationShort,
                    width: i == current ? tokens.spacingLg : tokens.spacingSm,
                    height: tokens.spacingSm,
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: i == current
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
