import 'dart:math' as math;

import 'package:splitly/core/core.dart';

import '../../domain/balances.dart';
import '../../domain/group.dart';
import '../../domain/people.dart';
import '../../domain/tab_book.dart';
import '../pages/settle_page.dart';
import 'common.dart';

/// Balance bars per member and the payments that clear them.
class BalancesSection extends StatelessWidget {
  const BalancesSection({super.key, required this.book, required this.group});

  final TabBook book;
  final Group group;

  @override
  Widget build(BuildContext context) {
    final balances = book.balancesIn(group);
    final debts = book.debtsIn(group);
    final largest = balances.values.fold<int>(
      1,
      (m, v) => math.max(m, v.abs()),
    );
    final members = {...group.members, ...balances.keys}.toList()
      ..sort((a, b) => (balances[b] ?? 0).compareTo(balances[a] ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Where everyone stands'),
        for (final m in members)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: _BalanceBar(
              id: m,
              cents: balances[m] ?? 0,
              largest: largest,
              book: book,
              group: group,
            ),
          ),
        const SectionHeader('Payments to make'),
        if (debts.isEmpty)
          const Pill('Everyone is settled', icon: Icons.check_rounded),
        for (final d in debts)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.sm),
            child: DebtCard(d, group: group, book: book),
          ),
        const SizedBox(height: Gap.sm),
        Muted(
          group.simplifies
              ? 'Debts are combined into as few payments as possible.'
              : 'Every debt is shown as it arose. Turn on combined debts in '
                    'the group settings for fewer payments.',
          maxLines: 3,
        ),
      ],
    );
  }
}

/// Bar that grows right for credit and left for debt.
class _BalanceBar extends StatelessWidget {
  const _BalanceBar({
    required this.id,
    required this.cents,
    required this.largest,
    required this.book,
    required this.group,
  });

  final String id;
  final int cents;
  final int largest;
  final TabBook book;
  final Group group;

  @override
  Widget build(BuildContext context) {
    final color = balanceColor(context, cents);
    return Row(
      children: [
        PersonAvatar(id, book: book, size: 34),
        const SizedBox(width: Gap.md),
        SizedBox(
          width: 62,
          child: Text(
            book.nameOf(id),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final half = constraints.maxWidth / 2;
              final width = half * cents.abs() / largest;
              return SizedBox(
                height: 20,
                child: Stack(
                  children: [
                    Positioned(
                      left: cents < 0 ? half - width : half,
                      width: width,
                      top: 3,
                      bottom: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                    Positioned(
                      left: half - 1,
                      width: 2,
                      top: 0,
                      bottom: 0,
                      child: ColoredBox(color: context.colors.outlineVariant),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: Gap.sm),
        SizedBox(
          width: 82,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              cents == 0
                  ? 'Even'
                  : '${cents > 0 ? '+' : '-'}'
                        '${group.currency.format(cents.abs())}',
              style: context.text.titleSmall?.copyWith(
                color: cents == 0 ? context.colors.onSurfaceVariant : color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DebtCard extends StatelessWidget {
  const DebtCard(
    this.debt, {
    super.key,
    required this.group,
    required this.book,
    this.showGroup = false,
  });

  final Debt debt;
  final Group group;
  final TabBook book;
  final bool showGroup;

  @override
  Widget build(BuildContext context) {
    final isMine = debt.involves(me);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          AvatarStack([debt.from, debt.to], book: book, size: 36),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showGroup
                      ? group.name
                      : '${book.nameOf(debt.from)} to ${book.inlineNameOf(debt.to)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  group.currency.format(debt.cents),
                  style: context.text.bodyMedium?.copyWith(
                    color: isMine
                        ? balanceColor(context, debt.to == me ? 1 : -1)
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () =>
                context.push<void>(SettlePage(groupId: group.id, debt: debt)),
            child: const Text('Settle'),
          ),
        ],
      ),
    );
  }
}
