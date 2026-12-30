import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SwipeDeckExample(),
  ),
);

class SwipeDeckExample extends StatefulWidget {
  const SwipeDeckExample({super.key});

  @override
  State<SwipeDeckExample> createState() => _SwipeDeckExampleState();
}

class _SwipeDeckExampleState extends State<SwipeDeckExample> {
  final SwipeDeckController _deck = SwipeDeckController();
  int _index = 0;
  bool _favorite = false;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<Widget> pages = <Widget>[
      _surface(
        const Color(0xff92e5fa),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.water_drop, size: 96),
            Text('Océano Azul', style: text.headlineMedium),
            const Text('Soda italiana de mora azul'),
            IconButton(
              tooltip: _favorite
                  ? 'Quitar de favoritos'
                  : 'Guardar en favoritos',
              onPressed: () => setState(() => _favorite = !_favorite),
              icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border),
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
                    child: SwipeDeckWidget(
                      controller: _deck,
                      onChanged: (int index) => setState(() => _index = index),
                      children: pages,
                    ),
                  ),
                  const SizedBox(height: 48),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        '${_index + 1} de ${pages.length}',
                        style: text.titleMedium,
                      ),
                      FilledButton(
                        onPressed: _deck.next,
                        child: const Text('Siguiente'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Toca la ficha o desliza hacia un lado.'),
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
