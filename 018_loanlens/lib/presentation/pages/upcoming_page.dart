import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../../domain/money.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import 'debt_detail_page.dart';

/// Expected instalments for the next year.
class UpcomingPage extends StatelessWidget {
  const UpcomingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dues = upcomingDues(
      context.watchDebts(),
      DateTime(now.year + 1, now.month, now.day),
    );
    final months = <DateTime, List<Due>>{};
    for (final due in dues) {
      months.putIfAbsent(monthOf(due.date), () => []).add(due);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Payment calendar')),
      body: months.isEmpty
          ? const EmptyState(
              icon: Icons.event_available_rounded,
              title: 'Nothing to pay',
              message: 'Instalments of tracked loans appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                AppCard(
                  child: BarChart(
                    height: 130,
                    highlight: 0,
                    points: [
                      for (final MapEntry(:key, :value) in months.entries)
                        ChartPoint(
                          Fmt.pattern('MMMMM', key),
                          sumMoney(value.map((d) => d.amount)),
                        ),
                    ],
                  ),
                ),
                for (final MapEntry(:key, :value) in months.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            Fmt.pattern('MMMM y', key),
                            style: context.text.titleMedium,
                          ),
                        ),
                        Text(
                          context.money(sumMoney(value.map((d) => d.amount))),
                        ),
                      ],
                    ),
                  ),
                  ListCard(
                    children: [
                      for (final due in value) _DueRow(due: due, now: now),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _DueRow extends StatelessWidget {
  const _DueRow({required this.due, required this.now});

  final Due due;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final late = daysBetween(now, due.date) < 0;
    return ListTile(
      leading: SizedBox(
        width: 34,
        child: Text(
          '${due.date.day}',
          textAlign: TextAlign.center,
          style: context.text.titleLarge?.copyWith(
            color: late
                ? context.colors.error
                : debtColor(context, due.debt.kind),
          ),
        ),
      ),
      title: Text(due.debt.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(late ? 'Overdue' : Fmt.pattern('EEEE', due.date)),
      trailing: Text(context.money(due.amount), style: context.text.titleSmall),
      onTap: () => context.push<void>(DebtDetailPage(id: due.debt.id)),
    );
  }
}
