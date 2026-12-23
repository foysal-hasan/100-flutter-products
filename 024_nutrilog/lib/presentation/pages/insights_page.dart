import 'package:flutter/services.dart';
import 'package:nutrilog/core/core.dart';

import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../../domain/profile.dart';
import '../../domain/user_prefs.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/macro_style.dart';
import 'nutrients_page.dart';
import 'targets_page.dart';
import 'weight_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 7;

  Future<void> _export(Diary diary) async {
    await Clipboard.setData(ClipboardData(text: diaryCsv(diary)));
    if (mounted) context.toast('${diary.entries.length} entries copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final diary = context.watchDiary();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: diary.entries.isEmpty ? null : () => _export(diary),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: CollectionView<FoodEntry>(
        empty: const EmptyState(
          icon: Icons.donut_large_rounded,
          title: 'Log a meal to see insights',
        ),
        builder: (context, _) {
          final today = DateTime.now().dateOnly;
          final EnergyUnit unit = context.select(
            (PrefsCubit c) => c.state.energy,
          );
          final days = [for (var i = _days; i >= 1; i--) addDays(today, -i)];
          final average = diary.average(_days, today);
          final hits = days.where(diary.onTarget).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              ChoiceChips<int>(
                values: const [7, 14, 30],
                selected: _days,
                labelOf: (d) => 'Last $d days',
                onSelected: (d) => setState(() => _days = d),
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Average on logged days',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      context.energy(average.calories),
                      style: context.text.displaySmall,
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(
                      '$hits of $_days days within 10% of target',
                      style: context.text.titleSmall?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(height: Gap.lg),
                    BarChart(
                      height: 170,
                      format: _days == 7
                          ? (v) => v == 0 ? '' : Fmt.number(v)
                          : null,
                      points: [
                        for (final (i, day) in days.indexed)
                          ChartPoint(
                            _days == 7
                                ? Fmt.pattern('E', day)
                                : i % (_days ~/ 5) == 0
                                ? '${day.day}'
                                : '',
                            unit.from(diary.eatenOn(day).calories).toDouble(),
                            color: diary.onTarget(day)
                                ? null
                                : context.colors.tertiary,
                          ),
                      ],
                    ),
                    const SizedBox(height: Gap.md),
                    Row(
                      spacing: Gap.lg,
                      children: [
                        _Key(context.colors.primary, 'On target'),
                        _Key(context.colors.tertiary, 'Off target'),
                      ],
                    ),
                  ],
                ),
              ),
              const SectionHeader('Where calories come from'),
              _Split(average),
              const SizedBox(height: Gap.md),
              const _Links(),
              const SectionHeader('Most logged'),
              for (final (name, count) in diary.frequent(today).take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(name, style: context.text.bodyLarge),
                      ),
                      Text('$count×', style: context.text.titleSmall),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icon(Icons.circle, size: 10, color: color),
      Text(label, style: context.text.labelMedium),
    ],
  );
}

class _Split extends StatelessWidget {
  const _Split(this.average);

  final Macros average;

  @override
  Widget build(BuildContext context) {
    final parts = [
      ('Protein', average.protein, average.protein * 4, proteinColor),
      ('Carbs', average.carbs, average.carbs * 4, carbsColor),
      ('Fat', average.fat, average.fat * 9, fatColor),
    ];
    return AppCard(
      child: Row(
        children: [
          DonutChart(
            size: 116,
            thickness: 18,
            points: [
              for (final (label, _, kcal, color) in parts)
                ChartPoint(label, kcal, color: color),
            ],
          ),
          const SizedBox(width: Gap.xl),
          Expanded(
            child: Column(
              spacing: Gap.md,
              children: [
                for (final (label, grams, kcal, color) in parts)
                  Row(
                    children: [
                      Icon(Icons.circle, size: 11, color: color),
                      const SizedBox(width: Gap.sm),
                      Expanded(child: Text(label)),
                      Text(
                        '${grams.round()} g · ${Fmt.percent(ratio(kcal, average.calories))}',
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) {
    final weighIns = [...context.watch<CollectionCubit<WeighIn>>().items]
      ..sort((a, b) => b.date.compareTo(a.date));
    final diary = context.watchDiary();
    final average = diary.average(7, DateTime.now());
    final good = Nutrient.values.where((n) => n.isGood(n.of(average))).length;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (i, (icon, title, detail, page)) in [
            (
              Icons.grass_rounded,
              'Fibre, sugar and sodium',
              '$good of ${Nutrient.values.length} in range',
              const NutrientsPage() as Widget,
            ),
            (
              Icons.monitor_weight_outlined,
              'Weight',
              weighIns.isEmpty
                  ? 'Add your first weigh-in'
                  : context.massUnit.format(weighIns.first.kg),
              const WeightPage(),
            ),
            (
              Icons.track_changes_rounded,
              'Targets',
              '${context.energy(diary.targetOn(DateTime.now()).calories)} a day',
              const TargetsPage(),
            ),
          ].indexed) ...[
            if (i > 0) const Divider(indent: 56),
            ListTile(
              leading: Icon(icon, color: context.colors.primary),
              title: Text(title),
              subtitle: Text(detail),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(page),
            ),
          ],
        ],
      ),
    );
  }
}
