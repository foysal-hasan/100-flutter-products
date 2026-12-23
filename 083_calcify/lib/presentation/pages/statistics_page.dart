import 'package:calcify/core/core.dart';

import '../../domain/maths_tools.dart';
import '../widgets/shared.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  final _text = TextEditingController(
    text: '12, 15, 9, 15, 22, 18, 7, 15, 31, 12',
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final values = parseNumbers(_text.text);
    final stats = Statistics.of(values);
    String shown(double v) => context.shown(v, decimals: 4);
    return ToolScaffold(
      title: 'Statistics',
      children: [
        TextField(
          controller: _text,
          minLines: 3,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Values',
            helperText: 'Separate with spaces, commas or new lines',
          ),
        ),
        const SizedBox(height: 20),
        if (stats == null)
          const InputHint('Paste or type some numbers.')
        else ...[
          AnswerCard(
            label: 'Average of ${values.length}',
            value: shown(stats.mean),
            detail: 'Median ${shown(stats.median)}',
          ),
          if (values.length > 1 && values.length <= 24) ...[
            const SizedBox(height: 12),
            AppCard(
              child: BarChart(
                height: 130,
                points: [
                  for (final (i, v) in stats.sorted.indexed)
                    ChartPoint('${i + 1}', v < 0 ? 0 : v),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ResultCard([
            ResultRow('Sum', shown(stats.sum)),
            ResultRow('Smallest', shown(stats.sorted.first)),
            ResultRow('Largest', shown(stats.sorted.last)),
            ResultRow('Range', shown(stats.sorted.last - stats.sorted.first)),
            ResultRow(
              'Most common',
              stats.modes.isEmpty
                  ? 'None repeats'
                  : stats.modes.map(shown).join(', '),
            ),
            ResultRow('Standard deviation', shown(stats.deviation)),
          ]),
        ],
      ],
    );
  }
}
