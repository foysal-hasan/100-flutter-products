import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';

/// Sets the daily goal by hand or from body weight and activity.
class GoalPage extends StatefulWidget {
  const GoalPage({super.key});

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  double? _goal;

  void _save(int millilitres) {
    final goals = context.read<CollectionCubit<GoalChange>>();
    final change = GoalChange(
      from: DateTime.now().dateOnly,
      millilitres: millilitres,
    );
    goals.byId(change.id) == null ? goals.add(change) : goals.update(change);
    setState(() => _goal = null);
    context.toast('New goal starts today');
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    final unit = prefs.unit;
    final current = book.baseGoalOn(DateTime.now());
    final goal = _goal ?? current.toDouble();
    final suggested = suggestedGoal(
      weightKg: prefs.weightKg,
      activeMinutes: prefs.activeMinutes,
    );
    final history = [...context.watch<CollectionCubit<GoalChange>>().items]
      ..sort((a, b) => b.from.compareTo(a.from));
    return Scaffold(
      appBar: AppBar(title: const Text('Daily goal')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            unit.large(goal.round()),
            textAlign: TextAlign.center,
            style: context.text.displayLarge,
          ),
          Slider(
            value: goal,
            min: 1000,
            max: maxGoal.toDouble(),
            divisions: 80,
            onChanged: (v) => setState(() => _goal = v),
          ),
          FilledButton(
            onPressed: goal.round() == current
                ? null
                : () => _save(goal.round()),
            child: const Text('Save goal'),
          ),
          const SectionHeader('Find your goal'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Body weight: ${prefs.weightKg} kg',
                  style: context.text.titleSmall,
                ),
                Slider(
                  value: prefs.weightKg.toDouble(),
                  min: 35,
                  max: 150,
                  onChanged: (v) =>
                      cubit.save(prefs.copyWith(weightKg: v.round())),
                ),
                Text(
                  'Usual exercise: ${prefs.activeMinutes} min a day',
                  style: context.text.titleSmall,
                ),
                Slider(
                  value: prefs.activeMinutes.toDouble(),
                  max: 120,
                  divisions: 8,
                  onChanged: (v) =>
                      cubit.save(prefs.copyWith(activeMinutes: v.round())),
                ),
                const SizedBox(height: Gap.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        unit.large(suggested),
                        style: context.text.headlineSmall,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: suggested == goal.round()
                          ? null
                          : () => setState(() => _goal = suggested.toDouble()),
                      child: const Text('Use this'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader('Goal history'),
          Text(
            'Past days keep the goal they had at the time.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final change in history)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(unit.large(change.millilitres)),
              trailing: Text('from ${Fmt.date(change.from)}'),
            ),
          const SizedBox(height: Gap.md),
          Text(
            'Based on 35 ml per kilogram. General guidance only, not medical advice.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
