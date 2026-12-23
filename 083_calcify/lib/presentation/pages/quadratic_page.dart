import 'package:calcify/core/core.dart';

import '../../domain/maths_tools.dart';
import '../widgets/graph_view.dart';
import '../widgets/shared.dart';

class QuadraticPage extends StatefulWidget {
  const QuadraticPage({super.key});

  @override
  State<QuadraticPage> createState() => _QuadraticPageState();
}

class _QuadraticPageState extends State<QuadraticPage> with NumberInputs {
  @override
  void initState() {
    super.initState();
    controllerOf('a', '1');
    controllerOf('b', '-3');
    controllerOf('c', '-4');
  }

  @override
  Widget build(BuildContext context) {
    final a = numberOf('a');
    final b = numberOf('b');
    final c = numberOf('c');
    final solution = a == null || b == null || c == null
        ? null
        : QuadraticSolution.of(a, b, c);
    final vertex = solution?.vertex;
    return ToolScaffold(
      title: 'Quadratic',
      children: [
        Text(
          'ax² + bx + c = 0',
          textAlign: TextAlign.center,
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 12,
          children: [
            for (final key in const ['a', 'b', 'c'])
              Expanded(child: numberField(key, key)),
          ],
        ),
        const SizedBox(height: 20),
        if (solution == null)
          const InputHint('Enter a number for a, b and c.')
        else ...[
          AnswerCard(
            label: solution.roots.length > 1 ? 'Solutions' : 'Solution',
            value: solution.roots.isEmpty
                ? solution.steps.single
                : solution.roots.join('\n'),
          ),
          if (vertex != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: Card(
                child: GraphView(
                  curves: [
                    GraphCurve(
                      (x) => a! * x * x + b! * x + c!,
                      context.colors.primary,
                    ),
                  ],
                  window: GraphWindow.around(vertex.$1, vertex.$2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ResultCard([
              ResultRow(
                a! > 0 ? 'Lowest point' : 'Highest point',
                '(${context.shown(vertex.$1, decimals: 4)}, '
                '${context.shown(vertex.$2, decimals: 4)})',
              ),
            ]),
          ],
          const SectionHeader('Steps'),
          for (final (i, step) in solution.steps.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: context.colors.primary,
                child: Text(
                  '${i + 1}',
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
              ),
              title: Text(step, style: context.text.bodyLarge?.maths),
            ),
        ],
      ],
    );
  }
}
