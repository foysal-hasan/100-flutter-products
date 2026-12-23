import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/insights.dart';
import '../../domain/money.dart';
import '../../domain/rule.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import '../widgets/purchase_form.dart';
import '../widgets/rule_tile.dart';
import 'rule_edit_page.dart';

/// Rules that save without thinking about it.
class AutosavePage extends StatelessWidget {
  const AutosavePage({super.key});

  void _habit(BuildContext context, SaveRule rule) => context.addEntries([
    Entry(
      id: newId(),
      goalId: rule.goalId,
      amount: rule.amount,
      date: DateTime.now(),
      source: EntrySource.habit,
      note: rule.label,
    ),
  ], 'Nice! ${rule.label} went into the pot');

  @override
  Widget build(BuildContext context) {
    void create() => context.push<void>(const RuleEditPage());
    return Scaffold(
      appBar: AppBar(title: const Text('Autosave')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_rule',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New rule'),
      ),
      body: CollectionView<SaveRule>(
        empty: EmptyState(
          icon: Icons.bolt_rounded,
          title: 'Let it save itself',
          message: 'Fixed amounts, spare change or skipped treats.',
          actionLabel: 'Create a rule',
          onAction: create,
        ),
        builder: (context, rules) {
          final entries = context.watchAll<Entry>();
          final bySource = savingsBySource(entries);
          final monthly = sumMoney(rules.map((r) => r.monthly));
          final goals = {for (final g in context.watchAll<Goal>()) g.id: g};
          final habits = rules
              .where((r) => r.kind == RuleKind.habit && !r.paused)
              .toList();
          final roundUps = rules
              .where((r) => r.kind == RuleKind.roundUp && !r.paused)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.bolt_rounded,
                      label: 'Every month by itself',
                      value: context.money(monthly, decimals: 0),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      icon: Icons.toll_rounded,
                      color: context.colors.tertiary,
                      label: 'From small change',
                      value: context.money(
                        (bySource[EntrySource.roundUp] ?? 0) +
                            (bySource[EntrySource.habit] ?? 0),
                      ),
                    ),
                  ),
                ],
              ),
              if (roundUps.isNotEmpty) ...[
                const SizedBox(height: 12),
                AppCard(
                  onTap: () =>
                      context.sheet<void>((_) => PurchaseForm(rules: roundUps)),
                  child: Row(
                    spacing: 12,
                    children: [
                      IconBadge(
                        Icons.shopping_bag_rounded,
                        color: context.colors.tertiary,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bought something?',
                              style: context.text.titleSmall,
                            ),
                            Text(
                              'Round it up and keep the change',
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
              if (habits.isNotEmpty) ...[
                const SectionHeader('What did you skip today?'),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final h in habits)
                      _HabitButton(
                        rule: h,
                        goal: goals[h.goalId],
                        onTap: () => _habit(context, h),
                      ),
                  ],
                ),
              ],
              for (final kind in RuleKind.values)
                if (rules.any((r) => r.kind == kind)) ...[
                  SectionHeader(kind.label),
                  ListCard(
                    indent: 70,
                    children: [
                      for (final r in rules.where((r) => r.kind == kind))
                        RuleTile(rule: r, showGoal: true),
                    ],
                  ),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _HabitButton extends StatelessWidget {
  const _HabitButton({
    required this.rule,
    required this.goal,
    required this.onTap,
  });

  final SaveRule rule;
  final Goal? goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = potTone(context, goal);
    return Material(
      color: tone.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: goal == null ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Icon(Icons.add_circle_rounded, color: tone),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rule.label, style: context.text.titleSmall),
                  Text(
                    context.money(rule.amount),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
