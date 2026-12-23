import 'package:coinwise/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/csv_export.dart';
import '../../domain/entry.dart';
import '../../domain/ledger.dart';
import '../books_context.dart';

enum _Range {
  month('This month', 1),
  quarter('3 months', 3),
  half('6 months', 6),
  all('Everything', null);

  const _Range(this.label, this.months);

  final String label;
  final int? months;
}

/// Turns a selection of entries into spreadsheet-ready CSV.
class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  _Range _range = _Range.month;
  String? _walletId;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final months = _range.months;
    final from = months == null
        ? null
        : prefs.periodOf(DateTime.now()).shift(1 - months).start;
    final List<Entry> entries = books.ledger
        .where(
          (e) =>
              (from == null || !e.date.isBefore(from)) &&
              (_walletId == null || e.walletId == _walletId),
        )
        .latest;
    final ledger = Ledger(entries);
    final csv = entriesToCsv(entries, books);
    return Scaffold(
      appBar: AppBar(title: const Text('Export')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ChoiceChips<_Range>(
            values: _Range.values,
            labelOf: (r) => r.label,
            selected: _range,
            onSelected: (r) => setState(() => _range = r),
          ),
          const SizedBox(height: Gap.sm),
          ChoiceChips<String?>(
            values: [null, for (final w in books.wallets) w.id],
            labelOf: (id) => id == null ? 'All accounts' : books.walletName(id),
            selected: _walletId,
            onSelected: (id) => setState(() => _walletId = id),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(label: 'Entries', value: '${entries.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Income',
                  value: prefs.money(ledger.income, whole: true),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Expenses',
                  value: prefs.money(ledger.expense, whole: true),
                ),
              ),
            ],
          ),
          const SectionHeader('Preview'),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 42,
                dataRowMinHeight: 38,
                dataRowMaxHeight: 38,
                columnSpacing: 14,
                horizontalMargin: 14,
                dataTextStyle: context.text.bodySmall,
                headingTextStyle: context.text.labelMedium,
                columns: const [
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Description')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Amount'), numeric: true),
                ],
                rows: [
                  for (final e in entries.take(8))
                    DataRow(
                      cells: [
                        DataCell(Text(Fmt.dayMonth(e.date))),
                        DataCell(Text(e.title)),
                        DataCell(Text(books.category(e.categoryId).name)),
                        DataCell(Text(e.signedAmount.toStringAsFixed(2))),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (entries.length > 8)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: Text(
                'and ${entries.length - 8} more rows',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: Gap.xl),
          FilledButton.icon(
            onPressed: entries.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: csv));
                    if (context.mounted) {
                      context.toast('${entries.length} rows copied as CSV');
                    }
                  },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy CSV'),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Paste it into any spreadsheet. Expenses are negative.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
