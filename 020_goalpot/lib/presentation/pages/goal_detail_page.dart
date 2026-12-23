import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/rule.dart';
import '../pots.dart';
import '../widgets/entry_form.dart';
import '../widgets/entry_tile.dart';
import '../widgets/goal_sections.dart';
import '../widgets/kit.dart';
import '../widgets/move_form.dart';
import '../widgets/pot_jar.dart';
import '../widgets/rule_tile.dart';
import 'goal_edit_page.dart';
import 'rule_edit_page.dart';
import 'what_if_page.dart';

enum _Action { move, finish, reopen, delete }

class GoalDetailPage extends StatelessWidget {
  const GoalDetailPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, GoalProgress pot) {
    final goals = context.store<Goal>();
    final entries = context.store<Entry>();
    final rules = context.store<SaveRule>();
    final ownRules = rules.items.where((r) => r.goalId == id).toList();
    context.pop();
    goals.remove(id);
    for (final e in pot.entries) {
      entries.remove(e.id);
    }
    for (final r in ownRules) {
      rules.remove(r.id);
    }
    context.undoable('${pot.goal.name} deleted', () {
      goals.add(pot.goal);
      pot.entries.forEach(entries.add);
      ownRules.forEach(rules.add);
    });
  }

  Future<void> _finish(BuildContext context, GoalProgress pot) async {
    final goals = context.store<Goal>();
    if (!pot.isComplete &&
        !await context.confirm(
          title: 'Finish early?',
          message:
              '${Fmt.number(pot.remaining, decimals: 2)} is still missing. The pot moves to your finished ones.',
          action: 'Finish',
        )) {
      return;
    }
    if (!context.mounted) return;
    goals.update(pot.goal.copyWith(finishedOn: DateTime.now));
    context
      ..pop<void>()
      ..undoable(
        '${pot.goal.name} is done. Enjoy it!',
        () => goals.update(pot.goal),
      );
  }

  Future<void> _withdraw(BuildContext context, GoalProgress pot) async {
    if (pot.goal.isLockedOn(DateTime.now()) &&
        !await context.confirm(
          title: 'This pot is locked',
          message:
              'You wanted to leave it alone until ${Fmt.date(pot.goal.deadline)}. Take money out anyway?',
          action: 'Take out',
        )) {
      return;
    }
    if (!context.mounted) return;
    context.sheet<void>((_) => EntryForm(progress: pot, isDeposit: false));
  }

  @override
  Widget build(BuildContext context) {
    final pots = context.watchPots();
    final p = pots.where((p) => p.goal.id == id).firstOrNull;
    if (p == null) return const GonePage(what: 'Pot');
    final goal = p.goal;
    final rules = context
        .watchAll<SaveRule>()
        .where((r) => r.goalId == id)
        .toList();
    final canMove = goal.isActive && p.saved > 0 && pots.length > 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          IconButton(
            tooltip: 'Edit pot',
            onPressed: () => context.push<void>(GoalEditPage(existing: goal)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<_Action>(
            tooltip: 'More',
            onSelected: (action) => switch (action) {
              _Action.move => context.sheet<void>((_) => MoveForm(from: p)),
              _Action.finish => _finish(context, p),
              _Action.reopen => context.store<Goal>().update(
                goal.copyWith(finishedOn: () => null),
              ),
              _Action.delete => _delete(context, p),
            },
            itemBuilder: (_) => [
              if (canMove)
                const PopupMenuItem(
                  value: _Action.move,
                  child: Text('Move to another pot'),
                ),
              if (goal.isActive)
                const PopupMenuItem(
                  value: _Action.finish,
                  child: Text('Mark as finished'),
                )
              else
                const PopupMenuItem(
                  value: _Action.reopen,
                  child: Text('Open again'),
                ),
              const PopupMenuItem(
                value: _Action.delete,
                child: Text('Delete pot'),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: !goal.isActive
          ? null
          : BottomBar(
              child: p.isComplete
                  ? FilledButton.icon(
                      onPressed: () => _finish(context, p),
                      icon: const Icon(Icons.celebration_rounded),
                      label: const Text('Spend it and finish'),
                    )
                  : Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: p.saved > 0
                                ? () => _withdraw(context, p)
                                : null,
                            child: const Text('Take out'),
                          ),
                        ),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => context.sheet<void>(
                              (_) => EntryForm(progress: p, isDeposit: true),
                            ),
                            child: const Text('Deposit'),
                          ),
                        ),
                      ],
                    ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Center(child: PotJar(progress: p, height: 168)),
          const SizedBox(height: 14),
          Text(
            context.money(p.saved),
            textAlign: TextAlign.center,
            style: context.text.headlineLarge,
          ),
          Text(
            'of ${context.money(goal.target)} by ${Fmt.date(goal.deadline)}',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          if (goal.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              goal.note,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (goal.isActive) ...[
            PaceCard(
              progress: p,
              onWhatIf: () => context.push<void>(WhatIfPage(goalId: id)),
            ),
            const SizedBox(height: 14),
          ],
          MilestoneRow(progress: p),
          if (goal.costs.isNotEmpty) CostList(progress: p),
          if (goal.members.isNotEmpty) MemberList(progress: p),
          if (goal.isActive) ...[
            SectionHeader(
              'Saving by itself',
              actionLabel: 'Add',
              onAction: () => context.push<void>(RuleEditPage(goalId: id)),
            ),
            if (rules.isEmpty)
              const Text('Set an amount that moves here on its own.')
            else
              ListCard(
                indent: 70,
                children: [for (final r in rules) RuleTile(rule: r)],
              ),
          ],
          if (p.entries.length > 1) ...[
            const SectionHeader('Balance'),
            LineChart(
              values: p.history,
              color: potTone(context, goal),
              height: 120,
              labels: [
                Fmt.dayMonth(p.entries.first.date),
                Fmt.dayMonth(p.entries.last.date),
              ],
            ),
          ],
          const SectionHeader('History'),
          if (p.entries.isEmpty)
            const Text('No deposits yet.')
          else
            ListCard(
              indent: 70,
              children: [
                for (final e in p.entries.reversed.take(15))
                  EntryTile(entry: e),
              ],
            ),
        ],
      ),
    );
  }
}
