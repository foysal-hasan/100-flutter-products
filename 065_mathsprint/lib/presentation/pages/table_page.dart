import 'package:mathsprint/core/core.dart';

import '../../domain/facts.dart';
import '../train_context.dart';
import '../widgets/style.dart';

/// All facts of one table with time and mistakes.
class TablePage extends StatelessWidget {
  const TablePage({super.key, required this.n});

  final int n;

  @override
  Widget build(BuildContext context) {
    final facts = context.watchFacts.table(n);
    return Scaffold(
      appBar: AppBar(title: Text('Table of $n')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: Column(
              children: [
                for (final (i, fact) in facts.indexed)
                  ListTile(
                    onTap: () =>
                        context.sheet<void>((_) => FactSheet(a: n, b: i + 2)),
                    leading: Container(
                      width: 12,
                      height: 32,
                      decoration: BoxDecoration(
                        color: factColor(context, fact.state),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    title: Text(
                      '${i + 2} × $n = ${fact.product}',
                      style: context.text.titleMedium?.copyWith(fontSize: 18),
                    ),
                    trailing: Text(
                      fact.averageMs == null
                          ? fact.state.label
                          : secondsLabel(fact.averageMs! / 1000),
                      style: context.text.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: () => context.startFacts('Table of $n', facts),
          child: Text('Practise the $n times table'),
        ),
      ),
    );
  }
}

/// Dot picture, statistics and related facts of a × b.
class FactSheet extends StatelessWidget {
  const FactSheet({super.key, required this.a, required this.b});

  final int a;
  final int b;

  String _status(FactStats fact) {
    if (fact.attempts == 0) return 'Not tried yet';
    final time = fact.averageMs == null
        ? ''
        : ', ${secondsLabel(fact.averageMs! / 1000)} on average';
    return '${fact.attempts - fact.misses} of ${fact.attempts} right$time';
  }

  @override
  Widget build(BuildContext context) {
    final fact = context.watchFacts.of(a, b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$a × $b = ${a * b}',
          textAlign: TextAlign.center,
          style: context.text.displaySmall,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            CircleAvatar(
              radius: 5,
              backgroundColor: factColor(context, fact.state),
            ),
            Text(_status(fact), style: context.text.bodyLarge),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: SizedBox(
            width: b * 20.0,
            height: a * 20.0,
            child: CustomPaint(
              painter: _DotsPainter(
                rows: a,
                columns: b,
                first: context.colors.primary,
                second: context.colors.tertiary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          a > 5
              ? '$a rows of $b: 5 rows are ${5 * b}, ${a - 5} more '
                    '${a == 6 ? 'is' : 'are'} ${(a - 5) * b}.'
              : '$a rows of $b.',
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          a == b
              ? '${a * b} ÷ $a = $b'
              : '$b × $a = ${a * b}     ${a * b} ÷ $a = $b     '
                    '${a * b} ÷ $b = $a',
          textAlign: TextAlign.center,
          style: context.text.titleSmall,
        ),
      ],
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter({
    required this.rows,
    required this.columns,
    required this.first,
    required this.second,
  });

  final int rows;
  final int columns;

  /// Colour of the first five rows.
  final Color first;
  final Color second;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / columns;
    for (var row = 0; row < rows; row++) {
      final paint = Paint()..color = row < 5 ? first : second;
      for (var column = 0; column < columns; column++) {
        canvas.drawCircle(
          Offset((column + 0.5) * cell, (row + 0.5) * cell),
          cell * 0.34,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.rows != rows || old.columns != columns || old.first != first;
}
