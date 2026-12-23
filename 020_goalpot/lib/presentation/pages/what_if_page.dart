import 'dart:math' as math;

import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/money.dart';
import '../../domain/rule.dart';
import '../pots.dart';
import '../widgets/kit.dart';

/// Tries monthly amounts and dates before committing to one.
class WhatIfPage extends StatefulWidget {
  const WhatIfPage({super.key, required this.goalId});

  final String goalId;

  @override
  State<WhatIfPage> createState() => _WhatIfPageState();
}

class _WhatIfPageState extends State<WhatIfPage> {
  double? _monthly;

  void _startRule(Goal goal, double amount) {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    final rules = context.store<SaveRule>();
    final rule = SaveRule(
      id: newId(),
      goalId: goal.id,
      kind: RuleKind.schedule,
      amount: amount,
      nextOn: next,
      anchorDay: next.day,
    );
    rules.add(rule);
    context
      ..pop<void>()
      ..undoable('Autosave starts tomorrow', () => rules.remove(rule.id));
  }

  @override
  Widget build(BuildContext context) {
    final p = context
        .watchPots()
        .where((p) => p.goal.id == widget.goalId)
        .firstOrNull;
    if (p == null) return const GonePage(what: 'Pot');
    final goal = p.goal;
    final top = math.max(50.0, (p.neededPerMonth * 3 / 10).ceil() * 10.0);
    final monthly = (_monthly ?? p.neededPerMonth.ceilToDouble()).clamp(
      0.0,
      top,
    );
    final done = p.doneWith(monthly);
    final late = done == null ? null : daysBetween(goal.deadline, done);
    final prefs = context.prefs;
    final steps = done == null
        ? 12
        : math.max(1, (done.year - p.now.year) * 12 + done.month - p.now.month);
    return Scaffold(
      appBar: AppBar(title: const Text('What if?')),
      bottomNavigationBar: BottomBar(
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: done == null || late == null || late <= 0
                    ? null
                    : () {
                        final cubit = context.store<Goal>();
                        cubit.update(goal.copyWith(deadline: done));
                        context.undoable(
                          'New date: ${Fmt.date(done)}',
                          () => cubit.update(goal),
                        );
                      },
                child: const Text('Move date'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: monthly <= 0
                    ? null
                    : () => _startRule(goal, monthly),
                child: const Text('Automate it'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${goal.name} would be full on'),
                Text(
                  done == null ? 'Never' : Fmt.pattern('d MMMM y', done),
                  style: context.text.headlineMedium?.copyWith(
                    color: late != null && late <= 0
                        ? context.colors.primary
                        : context.colors.error,
                  ),
                ),
                Text(
                  switch (late) {
                    null => 'Add at least a little each month',
                    <= 0 => 'In time for ${Fmt.date(goal.deadline)}',
                    _ => 'After your date, ${Fmt.date(goal.deadline)}',
                  },
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                LineChart(
                  height: 140,
                  color: potTone(context, goal),
                  values: [
                    for (var i = 0; i <= math.min(steps, 60); i++)
                      math.min(goal.target, p.saved + monthly * i),
                  ],
                  labels: [
                    'Now, ${context.money(p.saved, decimals: 0)}',
                    context.money(goal.target, decimals: 0),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text('Each month', style: context.text.bodyLarge),
              ),
              Text(
                prefs.money(monthly, decimals: 0),
                style: context.text.titleLarge?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: monthly,
            max: top,
            divisions: math.min(200, math.max(10, top ~/ 5)),
            label: prefs.money(monthly, decimals: 0),
            onChanged: (v) => setState(() => _monthly = roundCents(v)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, value) in [
                ('Just in time', p.neededPerMonth.ceilToDouble()),
                ('My pace so far', roundCents(p.dailyPace * 30.44)),
                ('Twice as fast', p.neededPerMonth.ceilToDouble() * 2),
              ])
                if (value > 0 && value <= top)
                  ActionChip(
                    label: Text(label),
                    onPressed: () => setState(() => _monthly = value),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
