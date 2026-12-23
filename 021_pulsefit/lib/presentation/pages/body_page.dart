import 'package:pulsefit/core/core.dart';

import '../../domain/body.dart';
import '../cubits/prefs_cubit.dart';
import '../training_context.dart';
import '../widgets/body_entry_sheet.dart';

class BodyPage extends StatelessWidget {
  const BodyPage({super.key});

  void _delete(BuildContext context, BodyEntry entry) {
    final cubit = context.read<CollectionCubit<BodyEntry>>()..remove(entry.id);
    context.undoToast('Weigh-in deleted', () => cubit.add(entry));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Body')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.sheet<void>((_) => const BodyEntrySheet()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Weigh in'),
    ),
    body: CollectionView<BodyEntry>(
      empty: const EmptyState(
        icon: Icons.monitor_weight_outlined,
        title: 'No weigh-ins yet',
        message: 'Weigh yourself at the same time of day for a clean trend.',
      ),
      builder: (context, items) {
        final entries = [...items]..sort((a, b) => b.date.compareTo(a.date));
        final unit = context.unit;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            _BodyTrend(entries: entries),
            const SectionHeader('Weigh-ins'),
            for (final (i, entry) in entries.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () =>
                    context.sheet<void>((_) => BodyEntrySheet(entry: entry)),
                title: Text(unit.format(entry.weight)),
                subtitle: Text(
                  [
                    Fmt.weekday(entry.date),
                    if (entry.bodyFat != null)
                      '${entry.bodyFat!.toStringAsFixed(1)}% fat',
                    if (entry.waist != null)
                      '${entry.waist!.toStringAsFixed(1)} cm waist',
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (i + 1 < entries.length)
                      _Delta(entry.weight - entries[i + 1].weight),
                    IconButton(
                      tooltip: 'Delete weigh-in',
                      onPressed: () => _delete(context, entry),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Delta extends StatelessWidget {
  const _Delta(this.kg);

  final double kg;

  @override
  Widget build(BuildContext context) => Text(
    kg.abs() < 0.05
        ? 'same'
        : '${kg > 0 ? '+' : '-'}${context.unit.number(kg.abs())}',
    style: context.text.titleSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

class _BodyTrend extends StatelessWidget {
  const _BodyTrend({required this.entries});

  /// Newest first.
  final List<BodyEntry> entries;

  @override
  Widget build(BuildContext context) {
    final unit = context.unit;
    final goal = context.select((PrefsCubit c) => c.state.goalWeight);
    final current = entries.first.weight;
    final trend = weeklyWeightTrend(entries, DateTime.now());
    final weeks = weeksToGoal(current, goal, trend);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  unit.format(current),
                  style: context.text.displaySmall,
                ),
              ),
              if (trend != null)
                Pill(
                  '${trend > 0 ? '+' : '-'}${unit.number(trend.abs())} ${unit.label} / week',
                  icon: trend > 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                ),
            ],
          ),
          Text(
            switch (weeks) {
              0 => 'You are at your goal of ${unit.format(goal)}',
              null => 'Goal ${unit.format(goal)}',
              _ => 'Goal ${unit.format(goal)}, about $weeks weeks away',
            },
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (entries.length > 1) ...[
            const SizedBox(height: Gap.lg),
            LineChart(
              values: [for (final e in entries.reversed) unit.fromKg(e.weight)],
              height: 130,
              labels: [
                Fmt.dayMonth(entries.last.date),
                Fmt.dayMonth(entries.first.date),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
