import 'package:invoicely/core/core.dart';

import '../../domain/money.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../widgets/kit.dart';
import '../widgets/timer_card.dart';
import 'expense_edit_page.dart';
import 'time_edit_page.dart';

/// Time and expenses, the raw material of invoices.
class WorkPage extends StatefulWidget {
  const WorkPage({super.key});

  @override
  State<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends State<WorkPage> {
  bool _showTime = true;
  bool _unbilledOnly = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Work')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_work',
      onPressed: () => context.push<void>(
        _showTime ? const TimeEditPage() : const ExpenseEditPage(),
      ),
      icon: const Icon(Icons.add_rounded),
      label: Text(_showTime ? 'Log time' : 'Add expense'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('Time')),
            ButtonSegment(value: false, label: Text('Expenses')),
          ],
          selected: {_showTime},
          onSelectionChanged: (v) => setState(() => _showTime = v.first),
        ),
        const SizedBox(height: 14),
        if (_showTime) const TimerCard(),
        Row(
          children: [
            const Expanded(child: Text('Not billed yet only')),
            Switch(
              value: _unbilledOnly,
              onChanged: (v) => setState(() => _unbilledOnly = v),
            ),
          ],
        ),
        if (_showTime)
          _TimeList(unbilledOnly: _unbilledOnly)
        else
          _ExpenseList(unbilledOnly: _unbilledOnly),
      ],
    ),
  );
}

class _TimeList extends StatelessWidget {
  const _TimeList({required this.unbilledOnly});

  final bool unbilledOnly;

  @override
  Widget build(BuildContext context) => CollectionView<TimeEntry>(
    empty: const EmptyState(
      icon: Icons.timer_outlined,
      title: 'No time logged yet',
      message: 'Start the timer or add hours by hand.',
    ),
    builder: (context, all) {
      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
      final week = all.where((t) => !t.date.isBefore(monday));
      final days = <DateTime, List<TimeEntry>>{};
      final sorted = all.where((t) => !unbilledOnly || t.isUnbilled).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      for (final t in sorted) {
        days.putIfAbsent(t.date.dateOnly, () => []).add(t);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  label: 'This week',
                  value: formatMinutes(week.fold(0, (s, t) => s + t.minutes)),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Ready to bill',
                  value: context.money(
                    sumMoney(
                      all.where((t) => t.isUnbilled).map((t) => t.amount),
                    ),
                    decimals: 0,
                  ),
                ),
              ),
            ],
          ),
          if (days.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.task_alt_rounded,
                title: 'All time is billed',
              ),
            ),
          for (final MapEntry(:key, :value) in days.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Fmt.weekday(key),
                      style: context.text.titleSmall,
                    ),
                  ),
                  Text(
                    formatMinutes(value.fold(0, (s, t) => s + t.minutes)),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            ListCard(children: [for (final t in value) TimeTile(entry: t)]),
          ],
        ],
      );
    },
  );
}

class TimeTile extends StatelessWidget {
  const TimeTile({super.key, required this.entry});

  final TimeEntry entry;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(entry.task, maxLines: 1, overflow: TextOverflow.ellipsis),
    titleTextStyle: context.text.titleSmall,
    subtitle: Text(
      context.companyOf(entry.clientId),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: _Amount(
      formatMinutes(entry.minutes),
      !entry.billable
          ? 'Not billable'
          : entry.invoiceId != null
          ? 'Billed'
          : context.money(entry.amount),
    ),
    onTap: () => context.push<void>(TimeEditPage(existing: entry)),
  );
}

class _Amount extends StatelessWidget {
  const _Amount(this.value, this.caption);

  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(value, style: context.text.titleSmall),
      Text(
        caption,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class _ExpenseList extends StatelessWidget {
  const _ExpenseList({required this.unbilledOnly});

  final bool unbilledOnly;

  @override
  Widget build(BuildContext context) => CollectionView<Expense>(
    empty: const EmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'No expenses yet',
      message: 'Track costs to see profit, and pass client costs on.',
    ),
    builder: (context, all) {
      final months = <DateTime, List<Expense>>{};
      final sorted = all.where((e) => !unbilledOnly || e.isUnbilled).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      for (final e in sorted) {
        months.putIfAbsent(monthOf(e.date), () => []).add(e);
      }
      if (months.isEmpty) {
        return const EmptyState(
          icon: Icons.task_alt_rounded,
          title: 'All client costs are billed',
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(:key, :value) in months.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Fmt.pattern('MMMM y', key),
                      style: context.text.titleSmall,
                    ),
                  ),
                  Text(
                    context.money(sumMoney(value.map((e) => e.amount))),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            ListCard(
              indent: 68,
              children: [
                for (final e in value)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    leading: IconBadge(
                      expenseIcon(e.category),
                      color: Color(e.category.color),
                      size: 40,
                    ),
                    title: Text(
                      e.vendor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    titleTextStyle: context.text.titleSmall,
                    subtitle: Text(
                      e.clientId == null
                          ? e.category.label
                          : 'For ${context.companyOf(e.clientId)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: _Amount(
                      context.money(e.amount),
                      e.invoiceId != null
                          ? 'Billed'
                          : e.isUnbilled
                          ? 'To bill'
                          : Fmt.dayMonth(e.date),
                    ),
                    onTap: () =>
                        context.push<void>(ExpenseEditPage(existing: e)),
                  ),
              ],
            ),
          ],
        ],
      );
    },
  );
}

IconData expenseIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.software => Icons.cloud_outlined,
  ExpenseCategory.travel => Icons.train_outlined,
  ExpenseCategory.materials => Icons.palette_outlined,
  ExpenseCategory.subcontractor => Icons.engineering_outlined,
  ExpenseCategory.office => Icons.chair_outlined,
};
