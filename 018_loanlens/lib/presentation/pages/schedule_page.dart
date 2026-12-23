import 'package:flutter/services.dart';
import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../../domain/money.dart';
import '../lens.dart';
import '../widgets/balance_chart.dart';

/// Every instalment of a loan, grouped by calendar year.
class SchedulePage extends StatefulWidget {
  const SchedulePage({
    super.key,
    required this.loan,
    this.extra = 0,
    this.lumps = const {},
  });

  final Loan loan;
  final double extra;
  final Map<int, double> lumps;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late final _rows = amortise(
    widget.loan,
    extra: widget.extra,
    lumps: widget.lumps,
  );
  DateTime _start = addMonths(DateTime.now(), 1);
  int? _openYear;

  Future<void> _export() async {
    await Clipboard.setData(ClipboardData(text: scheduleToCsv(_rows, _start)));
    if (mounted) context.toast('Copied ${_rows.length} rows as CSV');
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(_start.year - 30),
      lastDate: DateTime(_start.year + 5),
      helpText: 'First instalment',
    );
    if (picked != null) setState(() => _start = monthOf(picked));
  }

  @override
  Widget build(BuildContext context) {
    final years = <int, List<Instalment>>{};
    for (final row in _rows) {
      years
          .putIfAbsent(addMonths(_start, row.month - 1).year, () => [])
          .add(row);
    }
    final interest = sumMoney(_rows.map((r) => r.interest));
    final last = addMonths(_start, _rows.length - 1);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          IconButton(
            tooltip: 'First instalment',
            onPressed: _pickStart,
            icon: const Icon(Icons.edit_calendar_outlined),
          ),
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: _export,
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            sliver: SliverList.list(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Debt-free in ${Fmt.pattern('MMMM y', last)}',
                        style: context.text.titleLarge,
                      ),
                      Text(
                        '${_rows.length} instalments, ${context.money(interest, decimals: 0)} interest',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      BalanceChart(
                        height: 130,
                        start: _start,
                        series: [
                          BalanceSeries(
                            'Still owed',
                            [
                              widget.loan.principal,
                              for (final r in _rows) r.balance,
                            ],
                            context.colors.primary,
                            fill: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverList.builder(
              itemCount: years.length,
              itemBuilder: (context, i) {
                final MapEntry(key: year, value: rows) = years.entries
                    .elementAt(i);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _YearCard(
                    year: year,
                    rows: rows,
                    start: _start,
                    isOpen: _openYear == year,
                    onToggle: () => setState(
                      () => _openYear = _openYear == year ? null : year,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _YearCard extends StatelessWidget {
  const _YearCard({
    required this.year,
    required this.rows,
    required this.start,
    required this.isOpen,
    required this.onToggle,
  });

  final int year;
  final List<Instalment> rows;
  final DateTime start;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final principal = sumMoney(rows.map((r) => r.principal));
    final interest = sumMoney(rows.map((r) => r.interest));
    final paid = principal + interest;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Card(
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
              child: Column(
                spacing: 9,
                children: [
                  Row(
                    children: [
                      Text('$year', style: context.text.titleMedium),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${context.money(rows.last.balance, decimals: 0)} left',
                          style: muted,
                        ),
                      ),
                      Text(
                        context.money(paid, decimals: 0),
                        style: context.text.titleSmall,
                      ),
                      Icon(
                        isOpen
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: LinearProgressIndicator(
                      value: paid <= 0 ? 0 : principal / paid,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                      color: context.colors.primary,
                      backgroundColor: context.colors.tertiary,
                      semanticsLabel: 'Share that reduces the debt',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isOpen) ...[
            const Divider(),
            _TableRow(
              cells: const ['Month', 'Principal', 'Interest', 'Left'],
              style: context.text.labelSmall,
            ),
            for (final r in rows)
              _TableRow(
                cells: [
                  Fmt.pattern('MMM', addMonths(start, r.month - 1)),
                  context.money(r.principal),
                  context.money(r.interest),
                  context.money(r.balance, decimals: 0),
                ],
                style: context.text.bodySmall,
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.cells, required this.style});

  final List<String> cells;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    child: Row(
      children: [
        for (final (i, cell) in cells.indexed)
          Expanded(
            flex: i == 0 ? 2 : 3,
            child: Text(
              cell,
              maxLines: 1,
              textAlign: i == 0 ? TextAlign.start : TextAlign.end,
              style: style,
            ),
          ),
      ],
    ),
  );
}
