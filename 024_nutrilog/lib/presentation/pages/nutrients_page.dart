import 'package:nutrilog/core/core.dart';

import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';

/// Fibre, sugar and sodium against general guidance, with their sources.
class NutrientsPage extends StatefulWidget {
  const NutrientsPage({super.key});

  @override
  State<NutrientsPage> createState() => _NutrientsPageState();
}

class _NutrientsPageState extends State<NutrientsPage> {
  Nutrient _nutrient = Nutrient.fiber;

  @override
  Widget build(BuildContext context) {
    final n = _nutrient;
    final today = DateTime.now().dateOnly;
    final diary = context.watchDiary();
    final average = n.of(diary.average(7, today));
    final good = n.isGood(average);
    final sources = <String, double>{};
    for (var i = 1; i <= 7; i++) {
      for (final e in diary.on(addDays(today, -i))) {
        sources[e.name] = (sources[e.name] ?? 0) + n.of(e.macros);
      }
    }
    final top = sources.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sources.values.fold<double>(0, (a, b) => a + b);
    return Scaffold(
      appBar: AppBar(title: const Text('Nutrients')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<Nutrient>(
            values: Nutrient.values,
            selected: n,
            labelOf: (n) => n.label,
            onSelected: (n) => setState(() => _nutrient = n),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Fmt.number(average)} ${n.unit}',
                        style: context.text.displaySmall,
                      ),
                    ),
                    Pill(
                      good ? 'In range' : 'Watch this',
                      color: good
                          ? context.colors.primary
                          : context.colors.tertiary,
                    ),
                  ],
                ),
                Text(
                  '7-day average. General guidance: '
                  '${n.rule == NutrientRule.atLeast ? 'at least' : 'at most'} '
                  '${Fmt.number(n.reference)} ${n.unit} a day.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                BarChart(
                  height: 150,
                  format: (v) => v == 0 ? '' : Fmt.number(v),
                  points: [
                    for (var i = 7; i >= 1; i--)
                      ChartPoint(
                        Fmt.pattern('E', addDays(today, -i)),
                        n.of(diary.eatenOn(addDays(today, -i))),
                        color: n.isGood(n.of(diary.eatenOn(addDays(today, -i))))
                            ? null
                            : context.colors.tertiary,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader('Top sources'),
          for (final e in top.take(6))
            if (e.value > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(e.key, style: context.text.bodyLarge),
                        ),
                        Text(
                          '${Fmt.number(e.value)} ${n.unit}',
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : e.value / total,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
