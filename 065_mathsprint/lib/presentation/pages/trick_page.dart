import 'package:mathsprint/core/core.dart';

import '../../domain/trick.dart';
import '../train_context.dart';
import '../widgets/style.dart';

/// Worked examples, revealed step by step, then practice.
class TrickPage extends StatelessWidget {
  const TrickPage({super.key, required this.trick});

  final Trick trick;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(trick.skill.label)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Text(trick.title, style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          trick.summary,
          style: context.text.bodyLarge?.copyWith(fontSize: 17, height: 1.45),
        ),
        for (final (i, example) in trick.examples.indexed)
          _Example(example: example, number: i + 1, startsOpen: i == 0),
        const SectionHeader('Why it works'),
        Text(trick.why, style: context.text.bodyLarge?.copyWith(height: 1.45)),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: FilledButton(
        onPressed: () => context.startTrick(trick),
        child: const Text('Try it with 10 problems'),
      ),
    ),
  );
}

class _Example extends StatefulWidget {
  const _Example({
    required this.example,
    required this.number,
    required this.startsOpen,
  });

  final WorkedExample example;
  final int number;

  /// Shows every step at once.
  final bool startsOpen;

  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  late int _shown = widget.startsOpen ? _steps.length + 1 : 0;

  List<String> get _steps => widget.example.steps;
  bool get _isDone => _shown > _steps.length;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.startsOpen
                ? 'Example ${widget.number}'
                : 'Example ${widget.number}: solve it in your head first',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isDone
                ? '${widget.example.problem} = ${widget.example.answer}'
                : widget.example.problem,
            style: context.text.headlineMedium,
          ),
          for (final (i, step) in _steps.take(_shown).indexed)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.colors.tertiary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onTertiary,
                      ),
                    ),
                  ),
                  Expanded(child: Text(step, style: context.text.titleMedium)),
                ],
              ),
            ),
          if (!_isDone) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => setState(() => _shown++),
              child: Text(
                _shown == 0
                    ? 'Show the first step'
                    : _shown == _steps.length
                    ? 'Show the answer'
                    : 'Next step',
              ),
            ),
          ] else if (!widget.startsOpen) ...[
            const SizedBox(height: 12),
            const Pill('Solved', icon: Icons.check_rounded, color: goodGreen),
          ],
        ],
      ),
    ),
  );
}
