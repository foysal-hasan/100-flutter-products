import 'package:satoshi_view/core/core.dart';

import '../../domain/csv_import.dart';
import '../../domain/ledger.dart';
import '../../domain/transaction.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';

/// Turns pasted exchange CSV into transactions, with a check before saving.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _csv = TextEditingController();
  String? _walletId;
  bool _busy = false;

  static const _example =
      '$importHeader\n'
      '2026-03-02,buy,BTC,0.01,58200,2.10\n'
      '2026-04-15,buy,ETH,0.5,2890,1.45\n'
      '2026-06-20,sell,ETH,0.2,3105,0.62';

  @override
  void dispose() {
    _csv.dispose();
    super.dispose();
  }

  Future<void> _import(List<CoinTx> transactions) async {
    setState(() => _busy = true);
    final cubit = context.read<CollectionCubit<CoinTx>>();
    var saved = 0;
    for (final t in transactions) {
      if (await cubit.add(t)) saved++;
    }
    if (!mounted) return;
    context
      ..toast('$saved transactions imported')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final wallets = context.watchWallets();
    final market = context.watchMarket();
    final existing = context.watchTransactions();
    final walletId = _walletId ?? wallets.firstOrNull?.id;
    if (walletId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Import')),
        body: const EmptyState(
          icon: Icons.wallet_outlined,
          title: 'Add a wallet first',
        ),
      );
    }
    final result = parseCsv(
      _csv.text,
      coins: {for (final c in market.coins) c.id},
      walletId: walletId,
      now: DateTime.now(),
      existing: existing,
    );
    final problem = result.transactions.isEmpty
        ? null
        : ledgerProblem([...existing, ...result.transactions]);
    final count = result.transactions.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Import')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'Paste the rows from your exchange in this order: date, type, '
            'coin, amount, price and fee.',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            key: const ValueKey('csv'),
            controller: _csv,
            minLines: 6,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            style: context.text.bodySmall?.copyWith(height: 1.6),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: _example),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  setState(() => _csv.text = _csv.text.isEmpty ? _example : ''),
              child: Text(_csv.text.isEmpty ? 'Try an example' : 'Clear'),
            ),
          ),
          PickerRow(
            label: 'Into wallet',
            value: wallets.firstWhere((w) => w.id == walletId).name,
            leading: const Icon(Icons.wallet_outlined, size: 20),
            onTap: () async {
              final id = await pickOption<String>(
                context,
                title: 'Into wallet',
                values: [for (final w in wallets) w.id],
                selected: walletId,
                labelOf: (id) => wallets.firstWhere((w) => w.id == id).name,
              );
              if (id != null && mounted) setState(() => _walletId = id);
            },
          ),
          if (count > 0) ...[
            SectionHeader('$count ready to import'),
            InfoCard(
              rows: [
                for (final t in result.transactions.take(5))
                  InfoRow(
                    '${Fmt.date(t.date)} ${t.type.label.toLowerCase()}',
                    '${coinAmount(t.amount, t.coinId)} at '
                        '${Fmt.money(t.price)}',
                  ),
                if (count > 5) InfoRow('And more', '${count - 5} rows'),
              ],
            ),
          ],
          for (final error in [...result.errors, ?problem])
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: context.colors.error,
                  ),
                  const SizedBox(width: Gap.sm),
                  Expanded(child: Text(error, style: context.text.bodyMedium)),
                ],
              ),
            ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: count == 0 || problem != null || _busy
                ? null
                : () => _import(result.transactions),
            child: Text(
              count == 0
                  ? 'Nothing to import'
                  : 'Import $count ${count == 1 ? 'transaction' : 'transactions'}',
            ),
          ),
        ],
      ),
    );
  }
}
