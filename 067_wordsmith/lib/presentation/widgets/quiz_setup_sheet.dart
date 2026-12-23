import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/word.dart';
import '../pages/quiz_page.dart';
import 'editorial.dart';

/// Picks the kind and length of a quiz over [pool].
class QuizSetupSheet extends StatefulWidget {
  const QuizSetupSheet({
    super.key,
    required this.pool,
    required this.source,
    this.mode = QuizMode.meaning,
  });

  final List<Word> pool;
  final String source;
  final QuizMode mode;

  static Future<void> show(
    BuildContext context, {
    required List<Word> pool,
    required String source,
    QuizMode mode = QuizMode.meaning,
  }) => context.sheet<void>(
    (_) => QuizSetupSheet(pool: pool, source: source, mode: mode),
  );

  @override
  State<QuizSetupSheet> createState() => _QuizSetupSheetState();
}

class _QuizSetupSheetState extends State<QuizSetupSheet> {
  late QuizMode _mode = widget.mode;
  int _count = 10;

  @override
  Widget build(BuildContext context) {
    final usable = widget.pool.where(_mode.supports).length;
    final length = _count.clamp(0, usable);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Kicker(widget.source),
        const SizedBox(height: 4),
        Text('Set up a quiz', style: context.text.headlineSmall),
        const SizedBox(height: 14),
        RadioGroup<QuizMode>(
          groupValue: _mode,
          onChanged: (m) => setState(() => _mode = m ?? _mode),
          child: Column(
            children: [
              for (final m in QuizMode.values)
                RadioListTile<QuizMode>(
                  contentPadding: EdgeInsets.zero,
                  value: m,
                  title: Text(m.label, style: context.text.titleMedium),
                  subtitle: Text(m.description),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Kicker('Questions'),
        const SizedBox(height: 8),
        ChoiceChips<int>(
          values: const [5, 10, 20],
          selected: _count,
          onSelected: (c) => setState(() => _count = c),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: length == 0
              ? null
              : () {
                  final navigator = Navigator.of(context);
                  QuizPage.start(
                    navigator.context,
                    pool: widget.pool,
                    source: widget.source,
                    mode: _mode,
                    count: _count,
                    replace: true,
                  );
                },
          child: Text(
            length == 0
                ? 'No words fit this quiz'
                : length == 1
                ? 'Start with 1 question'
                : 'Start with $length questions',
          ),
        ),
      ],
    );
  }
}
