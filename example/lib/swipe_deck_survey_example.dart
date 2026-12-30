import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: defaultModelDesignSystem().toThemeData(brightness: Brightness.light),
    home: const SwipeDeckSurveyExample(),
  ),
);

enum _Answer {
  no('No', Icons.close, ModelInteractiveSemantic.danger),
  unsure('No sé', Icons.question_mark, ModelInteractiveSemantic.neutral),
  yes('Sí', Icons.check, ModelInteractiveSemantic.success);

  const _Answer(this.label, this.icon, this.intent);
  final String label;
  final IconData icon;
  final ModelInteractiveSemantic intent;
}

typedef _Question = ({String text, IconData icon, Color color});

const List<_Question> _questions = <_Question>[
  (
    text: '¿Te gusta el café sin azúcar?',
    icon: Icons.local_cafe_rounded,
    color: Color(0xffffd7ac),
  ),
  (
    text: '¿Le pondrías piña a una pizza?',
    icon: Icons.local_pizza_rounded,
    color: Color(0xffffbdb4),
  ),
  (
    text: '¿Prefieres el chocolate amargo?',
    icon: Icons.cookie_rounded,
    color: Color(0xffc8bafb),
  ),
  (
    text: '¿Te gusta la comida picante?',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xffffc090),
  ),
  (
    text: '¿Pides helado aunque haga frío?',
    icon: Icons.icecream_rounded,
    color: Color(0xffa9e3fa),
  ),
  (
    text: '¿Te gusta el sushi?',
    icon: Icons.set_meal_rounded,
    color: Color(0xffa3e8cd),
  ),
  (
    text: '¿Tomas té con leche?',
    icon: Icons.emoji_food_beverage_rounded,
    color: Color(0xffffdea3),
  ),
  (
    text: '¿Compartirías tu postre favorito?',
    icon: Icons.cake_rounded,
    color: Color(0xffffc4e3),
  ),
  (
    text: '¿Desayunarías sopa?',
    icon: Icons.soup_kitchen_rounded,
    color: Color(0xffb2dfc6),
  ),
  (
    text: '¿Probarías un plato sin saber qué lleva?',
    icon: Icons.restaurant_rounded,
    color: Color(0xffcabfff),
  ),
];

class SwipeDeckSurveyExample extends StatefulWidget {
  const SwipeDeckSurveyExample({super.key});

  @override
  State<SwipeDeckSurveyExample> createState() => _SwipeDeckSurveyExampleState();
}

class _SwipeDeckSurveyExampleState extends State<SwipeDeckSurveyExample> {
  final DsSwipeDeckController _deck = DsSwipeDeckController();
  final Map<int, _Answer> _answers = <int, _Answer>{};
  bool _finished = false;

  // Buttons and gestures share this single, post-animation write.
  void _record(DsSwipeDeckEvent event) {
    final _Answer answer = switch (event.action) {
      DsSwipeDeckAction.swipeLeft => _Answer.no,
      DsSwipeDeckAction.swipeRight => _Answer.yes,
      DsSwipeDeckAction.tap => _Answer.unsure,
      DsSwipeDeckAction.programmatic => throw StateError(
        'An answer is required',
      ),
    };
    setState(() => _answers[event.previousIndex] = answer);
  }

  void _restart() {
    setState(() {
      _answers.clear();
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: SizedBox(
              width: 390,
              child: _finished ? _results(context) : _survey(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _survey(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int current = _answers.length + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Encuesta de sabores',
                style: theme.textTheme.titleLarge,
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                '$current de ${_questions.length}',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ExcludeSemantics(
          child: Row(
            spacing: 4,
            children: <Widget>[
              for (int i = 0; i < _questions.length; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: i < current
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        SizedBox(
          height: 320,
          child: DsSwipeDeckWidget(
            loop: false,
            controller: _deck,
            onAction: _record,
            onCompleted: () => setState(() => _finished = true),
            children: <Widget>[
              for (final _Question question in _questions)
                _QuestionCard(question: question),
            ],
          ),
        ),
        const SizedBox(height: 48),
        Row(
          spacing: 8,
          children: <Widget>[
            for (final _Answer answer in _Answer.values)
              Expanded(
                child: DsPrimaryButtonWidget(
                  label: answer.label,
                  icon: answer.icon,
                  state: ModelInteractiveState(semantic: answer.intent),
                  onPressed: switch (answer) {
                    _Answer.no => _deck.swipeLeft,
                    _Answer.unsure => _deck.tap,
                    _Answer.yes => _deck.swipeRight,
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Desliza a la izquierda para «No» o a la derecha para «Sí». Toca la ficha para «No sé».',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _results(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        DsIconWidget(
          icon: Icons.check_circle_rounded,
          size: 64,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Encuesta completada',
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text('${_answers.length} respuestas'),
        const SizedBox(height: 24),
        for (final _Answer answer in <_Answer>[
          _Answer.yes,
          _Answer.no,
          _Answer.unsure,
        ])
          _resultRow(context, answer),
        const SizedBox(height: 16),
        DsPrimaryButtonWidget(
          label: 'Repetir encuesta',
          icon: Icons.replay,
          onPressed: _restart,
        ),
      ],
    );
  }

  Widget _resultRow(BuildContext context, _Answer answer) {
    final int count = _answers.values
        .where((_Answer value) => value == answer)
        .length;
    final double ratio = count / _answers.length;
    final ThemeData theme = Theme.of(context);
    final Color color = switch (answer) {
      _Answer.no => theme.colorScheme.error,
      _Answer.unsure => theme.colorScheme.outline,
      _Answer.yes => context.dsSemantic.success,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              DsIconWidget(icon: answer.icon, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(answer.label, style: theme.textTheme.titleMedium),
              ),
              Text('$count de ${_answers.length} · ${(ratio * 100).round()} %'),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: ratio,
              color: color,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question});
  final _Question question;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xff28233b);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            question.color,
            Color.lerp(question.color, Colors.white, 0.48)!,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            CircleAvatar(
              radius: 52,
              backgroundColor: Colors.white.withValues(alpha: 0.65),
              child: DsIconWidget(icon: question.icon, size: 56, color: ink),
            ),
            const SizedBox(height: 24),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 320,
                  child: Text(
                    question.text,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(color: ink, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
