import 'package:satoshi_view/core/core.dart';

import '../../domain/transaction.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/tx_tile.dart';
import 'import_page.dart';
import 'tx_form_page.dart';

/// Every transaction, or only those of one coin.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key, this.coinId});

  final String? coinId;

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _search = TextEditingController();
  String _query = '';
  TxType? _type;
  String? _walletId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _type = null;
      _walletId = null;
    });
  }

  Future<void> _pickWallet(List<CoinWallet> wallets) async {
    final id = await pickOption<String>(
      context,
      title: 'Wallet',
      values: ['', for (final w in wallets) w.id],
      selected: _walletId ?? '',
      labelOf: (id) => id.isEmpty
          ? 'All wallets'
          : wallets.firstWhere((w) => w.id == id).name,
    );
    if (id != null && mounted) {
      setState(() => _walletId = id.isEmpty ? null : id);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.coinId == null ? 'Activity' : '${widget.coinId} history',
      ),
      actions: [
        if (widget.coinId == null)
          IconButton(
            tooltip: 'Import CSV',
            onPressed: () => context.push<void>(const ImportPage()),
            icon: const Icon(Icons.upload_file_outlined),
          ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      heroTag: 'add-activity-${widget.coinId}',
      tooltip: 'Add transaction',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(TxFormPage(coinId: widget.coinId)),
      child: const Icon(Icons.add_rounded),
    ),
    body: CollectionView<CoinTx>(
      empty: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No transactions',
        message: 'Record a purchase or import a CSV from your exchange.',
        actionLabel: 'Import CSV',
        onAction: () => context.push<void>(const ImportPage()),
      ),
      builder: (context, all) {
        final market = context.watchMarket();
        final wallets = context.watchWallets();
        final wallet = wallets.where((w) => w.id == _walletId).firstOrNull;
        final results =
            all
                .where(
                  (t) =>
                      (widget.coinId == null || t.coinId == widget.coinId) &&
                      (_type == null || t.type == _type) &&
                      (_walletId == null ||
                          t.walletId == _walletId ||
                          t.toWalletId == _walletId) &&
                      '${t.coinId} ${market.coin(t.coinId)?.name} ${t.note} '
                              '${t.type.label}'
                          .toLowerCase()
                          .contains(_query.trim().toLowerCase()),
                )
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SearchField(
                controller: _search,
                hint: 'Coin, note or type',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.wallet_outlined, size: 18),
                    label: Text(wallet?.name ?? 'All wallets'),
                    onPressed: () => _pickWallet(wallets),
                  ),
                  const SizedBox(width: Gap.sm),
                  ChoiceChips<TxType?>(
                    values: const [null, ...TxType.values],
                    labelOf: (t) => t?.label ?? 'All',
                    selected: _type,
                    onSelected: (t) => setState(() => _type = t),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches',
                      message: 'No transaction fits these filters.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final t = results[i];
                        final startsMonth =
                            i == 0 ||
                            results[i - 1].date.month != t.date.month ||
                            results[i - 1].date.year != t.date.year;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (startsMonth)
                              SectionHeader(
                                Fmt.pattern('MMMM y', t.date),
                                padding: const EdgeInsets.only(
                                  top: 16,
                                  bottom: 2,
                                ),
                              ),
                            TxTile(t),
                          ],
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}
