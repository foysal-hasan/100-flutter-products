import 'package:vaultbank/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/statement.dart';
import '../bank_context.dart';
import '../widgets/fields.dart';
import '../widgets/transaction_tile.dart';

/// Monthly statements of one account with a running balance.
class StatementPage extends StatefulWidget {
  const StatementPage({super.key, required this.accountId});

  final String accountId;

  @override
  State<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends State<StatementPage> {
  DateTime? _month;

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final account = bank.account(widget.accountId);
    final months = statementMonths(bank.transactions, widget.accountId);
    if (account == null || months.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statements')),
        body: const EmptyState(
          icon: Icons.description_outlined,
          title: 'No statements yet',
          message: 'The first one appears after your first transaction.',
        ),
      );
    }
    final month = _month ?? months.first;
    final statement = Statement(
      account: account,
      month: month,
      transactions: bank.transactions,
    );
    final running = statement.running;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statements'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: statement.toCsv()));
              if (context.mounted) context.toast('Statement copied as CSV');
            },
            icon: const Icon(Icons.copy_all_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<DateTime>(
            values: months,
            labelOf: (m) => Fmt.pattern('MMM y', m),
            selected: month,
            onSelected: (m) => setState(() => _month = m),
          ),
          const SizedBox(height: Gap.lg),
          DetailCard(
            rows: [
              DetailRow('Account', '${account.name} ${account.number}'),
              DetailRow('Opening balance', Fmt.money(statement.opening)),
              DetailRow('Money in', Fmt.money(statement.moneyIn)),
              DetailRow('Money out', Fmt.money(statement.moneyOut)),
              DetailRow('Closing balance', Fmt.money(statement.closing)),
            ],
          ),
          SectionHeader('${statement.lines.length} transactions'),
          for (final (i, t) in statement.lines.indexed.toList().reversed)
            TransactionTile(
              t,
              detail:
                  '${Fmt.dayMonth(t.date)} · balance ${Fmt.money(running[i])}',
            ),
        ],
      ),
    );
  }
}
