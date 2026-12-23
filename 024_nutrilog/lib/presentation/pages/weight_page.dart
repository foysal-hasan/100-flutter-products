import 'package:nutrilog/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/prefs_cubit.dart';

class WeightPage extends StatelessWidget {
  const WeightPage({super.key});

  void _delete(BuildContext context, WeighIn weighIn) {
    final cubit = context.read<CollectionCubit<WeighIn>>()..remove(weighIn.id);
    context.undoToast('Weigh-in removed', () => cubit.add(weighIn));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Weight'),
      actions: [
        IconButton(
          tooltip: 'Add weigh-in',
          onPressed: () => context.sheet<void>((_) => const _WeighInSheet()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<WeighIn>(
      empty: EmptyState(
        icon: Icons.monitor_weight_outlined,
        title: 'No weigh-ins yet',
        message: 'Once a week is enough to see a trend.',
        actionLabel: 'Add weigh-in',
        onAction: () => context.sheet<void>((_) => const _WeighInSheet()),
      ),
      builder: (context, items) {
        final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
        final unit = context.massUnit;
        final trend = smoothWeights(items);
        final change = trend.last - trend.first;
        final goal = context.select((PrefsCubit c) => c.state.goalWeight);
        final toGo = trend.last - goal;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trend weight',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          unit.format(trend.last),
                          style: context.text.displaySmall,
                        ),
                      ),
                      Pill(
                        '${change <= 0 ? '-' : '+'}${unit.format(change.abs())}',
                      ),
                    ],
                  ),
                  Text(
                    toGo.abs() < 0.1
                        ? 'You are at your goal'
                        : '${unit.format(toGo.abs())} from your goal of ${unit.format(goal)}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (trend.length > 1) ...[
                    const SizedBox(height: Gap.lg),
                    LineChart(
                      values: trend,
                      height: 140,
                      labels: [
                        Fmt.dayMonth(sorted.last.date),
                        Fmt.dayMonth(sorted.first.date),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Text(
              'The trend smooths out water and salt, so a heavy day after a '
              'late dinner does not matter.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SectionHeader('Weigh-ins'),
            for (final w in sorted)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(unit.format(w.kg)),
                subtitle: Text(Fmt.weekday(w.date)),
                trailing: IconButton(
                  tooltip: 'Remove weigh-in',
                  onPressed: () => _delete(context, w),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _WeighInSheet extends StatefulWidget {
  const _WeighInSheet();

  @override
  State<_WeighInSheet> createState() => _WeighInSheetState();
}

class _WeighInSheetState extends State<_WeighInSheet> {
  final _form = GlobalKey<FormState>();
  final _weight = TextEditingController();

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final prefs = context.read<PrefsCubit>();
    final cubit = context.read<CollectionCubit<WeighIn>>();
    final kg = double.parse(_weight.text) / prefs.state.mass.perKg;
    final weighIn = WeighIn(date: DateTime.now(), kg: kg);
    cubit.byId(weighIn.id) == null ? cubit.add(weighIn) : cubit.update(weighIn);
    prefs.save(
      prefs.state.copyWith(profile: prefs.state.profile.copyWith(weightKg: kg)),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final unit = context.massUnit;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Weigh in', style: context.text.titleLarge),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _weight,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.number(
              min: (30 * unit.perKg).round(),
              max: (300 * unit.perKg).round(),
            ),
            decoration: InputDecoration(
              labelText: 'Weight today',
              suffixText: unit.name,
              helperText: 'Replaces an earlier weigh-in from today',
            ),
          ),
          const SizedBox(height: Gap.lg),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
