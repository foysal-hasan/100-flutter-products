import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../bank_context.dart';
import '../cubits/payments_cubit.dart';
import '../widgets/fields.dart';
import 'receipt_page.dart';

/// Moves money between the customer's own accounts.
class MovePage extends StatefulWidget {
  const MovePage({super.key, this.fromId});

  final String? fromId;

  @override
  State<MovePage> createState() => _MovePageState();
}

class _MovePageState extends State<MovePage> {
  final _amount = TextEditingController();
  late String? _fromId = widget.fromId;
  String? _toId;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _move(Account from, Account to) async {
    final result = await context.read<PaymentsCubit>().move(
      fromId: from.id,
      toId: to.id,
      amount: AmountInput.parse(_amount.text) ?? 0,
    );
    if (!mounted) return;
    if (result.receipt == null) {
      setState(() => _error = result.problem);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptPage(transactionId: result.receipt!.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watchBank().accounts;
    if (accounts.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Move money')),
        body: const EmptyState(
          icon: Icons.swap_horiz_rounded,
          title: 'You need two accounts for this',
        ),
      );
    }
    final from = accounts.firstWhere(
      (a) => a.id == _fromId,
      orElse: () => accounts.first,
    );
    final others = accounts.where((a) => a.id != from.id).toList();
    final to = others.firstWhere(
      (a) => a.id == _toId,
      orElse: () => others.first,
    );
    final busy = context.watch<PaymentsCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Move money')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AccountPicker(
            label: 'From',
            accounts: accounts,
            selected: from,
            onSelected: (id) => setState(() {
              if (id == to.id) _toId = from.id;
              _fromId = id;
            }),
          ),
          Center(
            child: IconButton(
              tooltip: 'Swap accounts',
              onPressed: () => setState(() {
                _fromId = to.id;
                _toId = from.id;
              }),
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
          AccountPicker(
            label: 'To',
            accounts: others,
            selected: to,
            onSelected: (id) => setState(() => _toId = id),
          ),
          const SizedBox(height: Gap.xl),
          AmountInput(controller: _amount, errorText: _error),
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final value in [50.0, 100.0, 500.0])
                if (value < from.balance)
                  ActionChip(
                    label: Text(Fmt.money(value, decimals: 0)),
                    onPressed: () => _amount.text = value.toStringAsFixed(2),
                  ),
              if (from.balance > 0)
                ActionChip(
                  label: const Text('Everything'),
                  onPressed: () =>
                      _amount.text = from.balance.toStringAsFixed(2),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: busy ? null : () => _move(from, to),
            child: Text(busy ? 'Moving' : 'Move money'),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Instant and free. Moves between your accounts do not count '
            'towards your payment limit.',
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
