import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../pages/goal_detail_page.dart';
import '../pots.dart';
import 'kit.dart';

IconData sourceIcon(EntrySource source, {bool isDeposit = true}) =>
    switch (source) {
      EntrySource.manual when isDeposit => Icons.south_west_rounded,
      EntrySource.manual => Icons.north_east_rounded,
      EntrySource.auto => Icons.bolt_rounded,
      EntrySource.roundUp => Icons.toll_rounded,
      EntrySource.habit => Icons.local_cafe_rounded,
      EntrySource.move => Icons.swap_horiz_rounded,
    };

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, this.goal});

  final Entry entry;

  /// Shown as title and opened on tap; left out inside the pot itself.
  final Goal? goal;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final isDeposit = e.amount >= 0;
    final kind = e.source == EntrySource.manual
        ? e.by.isNotEmpty
              ? 'From ${e.by}'
              : isDeposit
              ? 'Deposit'
              : 'Taken out'
        : e.source.label;
    final details = [
      if (goal != null) kind,
      if (e.note.isNotEmpty) e.note,
      Fmt.dayMonth(e.date),
    ].join(' · ');
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 14, right: 2),
      leading: IconBadge(
        sourceIcon(e.source, isDeposit: isDeposit),
        color: goal == null
            ? isDeposit
                  ? context.colors.primary
                  : context.colors.error
            : potTone(context, goal),
      ),
      title: Text(
        goal?.name ?? kind,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(details, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${isDeposit ? '+' : '-'}${context.money(e.amount.abs())}',
            style: context.text.titleSmall?.copyWith(
              color: isDeposit ? null : context.colors.error,
            ),
          ),
          IconButton(
            tooltip: 'Remove entry',
            onPressed: () => context.removeEntry(e),
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onTap: goal == null
          ? null
          : () => context.push<void>(GoalDetailPage(id: goal!.id)),
    );
  }
}
