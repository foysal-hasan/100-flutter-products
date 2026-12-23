import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/rule.dart';
import '../pages/rule_edit_page.dart';
import '../pots.dart';
import 'kit.dart';

IconData ruleIcon(RuleKind kind) => switch (kind) {
  RuleKind.schedule => Icons.bolt_rounded,
  RuleKind.roundUp => Icons.toll_rounded,
  RuleKind.habit => Icons.local_cafe_rounded,
};

class RuleTile extends StatelessWidget {
  const RuleTile({super.key, required this.rule, this.showGoal = false});

  final SaveRule rule;
  final bool showGoal;

  @override
  Widget build(BuildContext context) {
    final r = rule;
    final goal = context
        .watchAll<Goal>()
        .where((g) => g.id == r.goalId)
        .firstOrNull;
    final title = switch (r.kind) {
      RuleKind.schedule =>
        '${context.money(r.amount)} ${r.cadence.label.toLowerCase()}',
      RuleKind.roundUp =>
        'Round up to ${context.money(r.amount, decimals: 0)}${r.multiplier > 1 ? ', times ${r.multiplier}' : ''}',
      RuleKind.habit => '${r.label}, ${context.money(r.amount)}',
    };
    final detail = r.paused
        ? 'Paused'
        : r.kind == RuleKind.schedule
        ? 'Next ${Fmt.dayMonth(r.nextOn!)}${r.step > 0 ? ', then ${context.money(r.step, decimals: 0)} more each time' : ''}'
        : r.kind.hint;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 14, right: 8),
      leading: IconBadge(ruleIcon(r.kind), color: potTone(context, goal)),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(
        showGoal ? '${goal?.name ?? 'Removed pot'} · $detail' : detail,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Switch(
        value: !r.paused,
        onChanged: (on) {
          // A schedule that was paused starts again from today.
          final now = DateTime.now().dateOnly;
          final missed = r.nextOn != null && r.nextOn!.isBefore(now);
          context.store<SaveRule>().update(
            r.copyWith(paused: !on, nextOn: on && missed ? now : null),
          );
        },
      ),
      onTap: () => context.push<void>(RuleEditPage(existing: r)),
    );
  }
}
