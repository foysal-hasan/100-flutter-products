import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/tab_book.dart';
import '../pages/group_page.dart';
import 'common.dart';
import 'group_banner.dart';

/// What the user is owed and owes over all groups, per currency.
class TotalsCard extends StatelessWidget {
  const TotalsCard(this.book, {super.key});

  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final totals = book.totals;
    if (totals.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: balanceColor(context, 1),
              size: 30,
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(
                'You are settled up with everyone.',
                style: context.text.titleSmall,
              ),
            ),
          ],
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.md,
        children: [
          for (final (label, sign, pick) in [
            ('You are owed', 1, (({int owed, int owing}) t) => t.owed),
            ('You owe', -1, (({int owed, int owing}) t) => t.owing),
          ])
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Muted(label),
                    const SizedBox(height: 4),
                    if (totals.values.every((t) => pick(t) == 0))
                      Text('Nothing', style: context.text.titleLarge),
                    for (final MapEntry(:key, :value) in totals.entries)
                      if (pick(value) > 0)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            key.format(pick(value)),
                            style: context.text.titleLarge?.copyWith(
                              color: balanceColor(context, sign),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GroupCard extends StatelessWidget {
  const GroupCard(this.group, {super.key, required this.book});

  final Group group;
  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final net = book.myBalanceIn(group);
    final last = book.expensesOf(group.id).firstOrNull;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => context.push<void>(GroupPage(groupId: group.id)),
        child: GroupBanner(
          group: group,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(group.kind.icon, color: Colors.white, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        group.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  last == null
                      ? 'No expenses yet'
                      : '${last.title}, ${Fmt.dayMonth(last.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    AvatarStack(
                      group.members,
                      book: book,
                      size: 32,
                      border: Colors.white,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        net == 0
                            ? 'Settled'
                            : '${net > 0 ? '+' : '-'}'
                                  '${group.currency.format(net.abs())}',
                        style: context.text.labelLarge?.copyWith(
                          color: net < 0
                              ? const Color(0xFFCF3F3D)
                              : const Color(0xFF0B8262),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
