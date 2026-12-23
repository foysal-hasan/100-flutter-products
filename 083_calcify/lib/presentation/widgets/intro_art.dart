import 'package:calcify/core/core.dart';

import '../../domain/number_style.dart';
import '../../domain/sheet.dart';
import 'graph_view.dart';

/// A small live sheet, evaluated by the real engine.
class SheetArtwork extends StatelessWidget {
  const SheetArtwork({super.key});

  static const _text =
      '# Weekend away\n'
      'Train: 2 × 38.5\n'
      'Hotel: 2 × 94\n'
      'Food: 120\n'
      'total\n'
      'Each: prev ÷ 2';

  @override
  Widget build(BuildContext context) {
    final lines = evaluateSheet(_text);
    const style = NumberStyle();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: FittedBox(
          child: SizedBox(
            width: 300,
            child: Column(
              children: [
                for (final (i, source) in _text.split('\n').indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            source.replaceFirst('# ', ''),
                            style: lines[i].kind == LineKind.heading
                                ? context.text.titleLarge
                                : context.text.titleMedium?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                          ),
                        ),
                        if (lines[i].value case final value?)
                          Text(
                            style.apply(
                              value.toStringAsFixed(value % 1 == 0 ? 0 : 2),
                            ),
                            style: context.text.titleLarge?.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GraphArtwork extends StatelessWidget {
  const GraphArtwork({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: GraphView(
      window: const GraphWindow(unit: 9),
      curves: [
        GraphCurve((x) => x * x - 3, context.colors.primary),
        GraphCurve((x) => x * x * x / 4 - x, const Color(0xFF38BDF8)),
      ],
      points: const [
        (-1.732, 0, Color(0xFFF97316)),
        (1.732, 0, Color(0xFFF97316)),
      ],
    ),
  );
}
