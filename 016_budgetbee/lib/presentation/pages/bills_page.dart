import 'package:budgetbee/core/core.dart';

import '../../domain/bill.dart';
import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../widgets/bill_tile.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import 'bill_edit_page.dart';

class BillsPage extends StatelessWidget {
  const BillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final envelopes = context.watchAll<Envelope>();
    void create() => context.push<void>(const BillEditPage());
    return Scaffold(
      appBar: AppBar(title: const Text('Bills')),
      floatingActionButton: envelopes.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'new_bill',
              onPressed: create,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New bill'),
            ),
      body: CollectionView<Bill>(
        empty: EmptyState(
          icon: Icons.event_repeat_rounded,
          title: 'No bills yet',
          message: 'Add rent, power or memberships and never miss a due date.',
          actionLabel: envelopes.isEmpty ? null : 'Add a bill',
          onAction: create,
        ),
        builder: (context, bills) {
          final now = DateTime.now();
          final active = bills.where((b) => !b.paused).toList()
            ..sort((a, b) => a.nextDue.compareTo(b.nextDue));
          final overdue = active.where((b) => b.isOverdue(now)).toList();
          final soon = active
              .where(
                (b) => !b.isOverdue(now) && daysBetween(now, b.nextDue) <= 14,
              )
              .toList();
          final later = active
              .where((b) => daysBetween(now, b.nextDue) > 14)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              _BillsPanel(bills: active, now: now),
              for (final (title, group) in [
                ('Overdue', overdue),
                ('Next two weeks', soon),
                ('Later', later),
                ('Paused', bills.where((b) => b.paused).toList()),
              ])
                if (group.isNotEmpty) ...[
                  SectionHeader(title),
                  ListCard(
                    indent: 70,
                    children: [
                      for (final bill in group)
                        BillTile(
                          bill: bill,
                          envelope: envelopes
                              .where((e) => e.id == bill.envelopeId)
                              .firstOrNull,
                        ),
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

/// Four-week strip with a marker on every due day.
class _BillsPanel extends StatelessWidget {
  const _BillsPanel({required this.bills, required this.now});

  final List<Bill> bills;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final start = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final end = DateTime(start.year, start.month, start.day + 27);
    final due = <DateTime>{
      for (final bill in bills) ...bill.occurrencesUntil(end),
    };
    final next30 = sumMoney(
      bills.map(
        (b) =>
            b.amount *
            b
                .occurrencesUntil(DateTime(now.year, now.month, now.day + 30))
                .length,
      ),
    );
    final style = context.text.bodyMedium?.copyWith(color: ink);
    return HoneyPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Due in the next 30 days', style: style),
          Text(
            context.money(next30),
            style: context.text.headlineMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(color: ink),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var week = 0; week < 4; week++)
            Row(
              children: [
                for (var day = 0; day < 7; day++)
                  Expanded(
                    child: _DayCell(
                      date: DateTime(
                        start.year,
                        start.month,
                        start.day + week * 7 + day,
                      ),
                      today: now.dateOnly,
                      due: due,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.date, required this.today, required this.due});

  final DateTime date;
  final DateTime today;
  final Set<DateTime> due;

  @override
  Widget build(BuildContext context) {
    final isDue = due.contains(date);
    final past = date.isBefore(today);
    return Container(
      height: 32,
      margin: const EdgeInsets.all(2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDue ? ink : null,
        border: date == today ? Border.all(color: ink, width: 1.5) : null,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        '${date.day}',
        semanticsLabel: isDue
            ? '${Fmt.dayMonth(date)}, bill due'
            : Fmt.dayMonth(date),
        style: context.text.labelMedium?.copyWith(
          fontWeight: isDue ? FontWeight.w700 : FontWeight.w500,
          color: isDue ? honey : ink.withValues(alpha: past ? 0.45 : 0.9),
        ),
      ),
    );
  }
}
