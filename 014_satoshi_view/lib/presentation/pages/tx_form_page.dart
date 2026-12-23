import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/ledger.dart';
import '../../domain/plan.dart';
import '../../domain/transaction.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/price_fields.dart';

/// Records a transaction, edits [tx], or completes a [draft].
class TxFormPage extends StatefulWidget {
  const TxFormPage({
    super.key,
    this.tx,
    this.draft,
    this.plan,
    this.coinId,
    this.walletId,
    this.type = TxType.buy,
  });

  final CoinTx? tx;
  final CoinTx? draft;

  /// Savings plan that moves on once the purchase is saved.
  final SavingsPlan? plan;
  final String? coinId;
  final String? walletId;
  final TxType type;

  @override
  State<TxFormPage> createState() => _TxFormPageState();
}

class _TxFormPageState extends State<TxFormPage> {
  final _form = GlobalKey<FormState>();
  late final CoinTx? _source = widget.tx ?? widget.draft;
  late TxType _type = _source?.type ?? widget.type;
  late String _coinId = _source?.coinId ?? widget.coinId ?? 'BTC';
  late String? _walletId = _source?.walletId ?? widget.walletId;
  late String? _toWalletId = _source?.toWalletId;
  late DateTime _date = _source?.date ?? DateTime.now();
  late final _amount = TextEditingController(
    text: _source == null ? '' : _trim(_source.amount, 8),
  );
  late final _price = TextEditingController(
    text: _source == null ? '' : _trim(_source.price, 6),
  );
  late final _fee = TextEditingController(
    text: _source == null || _source.fee == 0 ? '' : _trim(_source.fee, 2),
  );
  late final _networkFee = TextEditingController(
    text: _source == null || _source.networkFee == 0
        ? ''
        : _trim(_source.networkFee, 8),
  );
  late final _note = TextEditingController(text: _source?.note);
  String? _error;

  static String _trim(double v, int digits) =>
      v.toStringAsFixed(digits).replaceFirst(RegExp(r'\.?0+$'), '');

  @override
  void initState() {
    super.initState();
    if (_source == null) _fillPrice();
  }

  @override
  void dispose() {
    for (final c in [_amount, _price, _fee, _networkFee, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Market price of the chosen coin on the chosen day.
  void _fillPrice() {
    final coin = context.read<CollectionCubit<Coin>>().byId(_coinId);
    if (coin == null) return;
    _price.text = _trim(coin.priceOn(_date, DateTime.now()), 6);
  }

  double _number(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  Future<void> _save(String walletId, String? toWalletId) async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    final isTransfer = _type == TxType.transfer;
    final cubit = context.read<CollectionCubit<CoinTx>>();
    final plans = context.read<CollectionCubit<SavingsPlan>>();
    final tx = CoinTx(
      id: widget.tx?.id ?? newId(),
      type: _type,
      coinId: _coinId,
      walletId: walletId,
      toWalletId: isTransfer ? toWalletId : null,
      amount: _number(_amount),
      price: _number(_price),
      date: _date,
      fee: isTransfer || _type == TxType.reward ? 0 : _number(_fee),
      networkFee: isTransfer ? _number(_networkFee) : 0,
      note: _note.text.trim(),
      planId: _source?.planId,
    );
    final problem = tx.networkFee >= tx.amount && isTransfer
        ? 'The network fee is larger than the amount'
        : ledgerProblem([...cubit.items.where((t) => t.id != tx.id), tx]);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final saved = await (widget.tx == null ? cubit.add(tx) : cubit.update(tx));
    if (!saved) return;
    if (widget.plan case final plan?) await plans.update(plan.advanced());
    if (mounted) context.pop<void>();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2010),
      lastDate: now,
    );
    if (day == null || !mounted) return;
    setState(() {
      _date = day.isSameDay(now) ? now : day.add(const Duration(hours: 12));
      _fillPrice();
    });
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final wallets = context.watchWallets();
    final ledger = context.watchLedger();
    // Money usually leaves the wallet that holds the coin.
    final holder = wallets
        .where((w) => ledger.balance(w.id, _coinId) > 0)
        .firstOrNull;
    final walletId =
        _walletId ??
        (_type.isIncoming ? null : holder?.id) ??
        wallets.firstOrNull?.id;
    if (walletId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('New transaction')),
        body: const EmptyState(
          icon: Icons.wallet_outlined,
          title: 'Add a wallet first',
          message: 'You find wallets on the Portfolio tab.',
        ),
      );
    }
    final others = wallets.where((w) => w.id != walletId).toList();
    final toWalletId = others.any((w) => w.id == _toWalletId)
        ? _toWalletId
        : others.firstOrNull?.id;
    String name(String? id) =>
        wallets.where((w) => w.id == id).firstOrNull?.name ?? 'Choose';
    final isTransfer = _type == TxType.transfer;
    final available = ledger.balance(walletId, _coinId);
    Future<void> pickWallet(ValueChanged<String> onPicked) async {
      final id = await pickOption<String>(
        context,
        title: 'Wallet',
        values: [for (final w in wallets) w.id],
        selected: walletId,
        labelOf: name,
        detailOf: (id) => coinAmount(ledger.balance(id, _coinId), _coinId),
      );
      if (id != null && mounted) setState(() => onPicked(id));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tx == null ? 'New transaction' : 'Edit transaction'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            ChoiceChips<TxType>(
              values: TxType.values,
              labelOf: (t) => t.label,
              selected: _type,
              onSelected: (t) => setState(() {
                _type = t;
                _error = null;
              }),
            ),
            const SizedBox(height: Gap.lg),
            PickerRow(
              label: 'Coin',
              value: market.coin(_coinId)?.name ?? _coinId,
              leading: CoinBadge(market.coin(_coinId), size: 30),
              onTap: () async {
                final id = await pickOption<String>(
                  context,
                  title: 'Coin',
                  values: [for (final c in market.coins) c.id],
                  selected: _coinId,
                  labelOf: (id) => market.coin(id)?.name ?? id,
                  leadingOf: (id) => CoinBadge(market.coin(id), size: 34),
                );
                if (id == null || !mounted) return;
                setState(() {
                  _coinId = id;
                  _fillPrice();
                });
              },
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              key: const ValueKey('amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: context.text.headlineSmall,
              validator: Validators.number(min: 0.00000001, max: 1e12),
              decoration: InputDecoration(
                labelText: 'Amount',
                suffixText: _coinId,
                errorMaxLines: 2,
              ),
            ),
            if (!_type.isIncoming && available > 0)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _amount.text = _trim(available, 8),
                  child: Text('All ${coinAmount(available, _coinId)}'),
                ),
              ),
            const SizedBox(height: Gap.md),
            PriceAndFeeFields(
              type: _type,
              coinId: _coinId,
              price: _price,
              fee: isTransfer ? _networkFee : _fee,
            ),
            const SizedBox(height: Gap.md),
            PickerRow(
              label: isTransfer ? 'From' : 'Wallet',
              value: name(walletId),
              leading: const Icon(Icons.wallet_outlined, size: 20),
              onTap: () => pickWallet((id) => _walletId = id),
            ),
            if (isTransfer) ...[
              const SizedBox(height: Gap.sm),
              PickerRow(
                label: 'To',
                value: name(toWalletId),
                leading: const Icon(Icons.arrow_downward_rounded, size: 20),
                onTap: () => pickWallet((id) => _toWalletId = id),
              ),
            ],
            const SizedBox(height: Gap.sm),
            PickerRow(
              label: 'Date',
              value: _date.isSameDay(DateTime.now())
                  ? 'Today'
                  : Fmt.date(_date),
              leading: const Icon(Icons.event_outlined, size: 20),
              onTap: _pickDate,
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _note,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Text(
                  _error!,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            FilledButton(
              onPressed: isTransfer && toWalletId == null
                  ? null
                  : () => _save(walletId, toWalletId),
              child: const Text('Save transaction'),
            ),
          ],
        ),
      ),
    );
  }
}
