import 'package:posly/core/core.dart';

import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../cubits/ticket_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/keypad.dart';
import '../widgets/ticket_parts.dart';
import 'receipt_page.dart';

/// Takes one or several payments until nothing is due.
class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late var _plan = PaymentPlan(context.read<TicketCubit>().state.totalCents);
  var _method = PaymentMethod.cash;

  /// Typed amount; null means the full amount due.
  int? _typed;
  var _tipPercent = 0;
  var _saving = false;

  int get _amount =>
      _typed ?? (_method == PaymentMethod.cash ? 0 : _plan.dueCents);
  int get _tip => _method == PaymentMethod.card
      ? (_plan.dueCents * _tipPercent / 100).round()
      : 0;

  Future<void> _pay() async {
    final next = _plan.isComplete
        ? _plan
        : _plan.pay(_method, _amount, tip: _tip);
    if (next == null) return;
    setState(() {
      _plan = next;
      _typed = null;
      _tipPercent = 0;
    });
    if (!next.isComplete) return;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final sale = await ShopDesk.of(context).completeSale(next);
    if (!mounted) return;
    if (sale == null) {
      setState(() => _saving = false);
      return;
    }
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => ReceiptPage(saleId: sale.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final due = _plan.dueCents;
    final isCash = _method == PaymentMethod.cash;
    final change = isCash ? _amount - due : 0;
    final isValid =
        _plan.isComplete || _plan.pay(_method, _amount, tip: _tip) != null;
    final isPartial = _amount > 0 && _amount < due;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          Muted(
            _plan.payments.isEmpty ? 'To pay' : 'Still to pay',
            center: true,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(context.money(due), style: context.text.displayMedium),
          ),
          const SizedBox(height: 14),
          for (final p in _plan.payments)
            AmountRow('Paid by ${p.method.label}', context.money(p.cents)),
          if (_plan.payments.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    setState(() => _plan = PaymentPlan(_plan.totalCents)),
                child: const Text('Start over'),
              ),
            ),
          SegmentedButton<PaymentMethod>(
            showSelectedIcon: false,
            segments: [
              for (final m in PaymentMethod.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() {
              _method = s.first;
              _typed = null;
            }),
          ),
          const SizedBox(height: 16),
          if (_method == PaymentMethod.card &&
              context.watch<PreferencesCubit>().state.askForTips) ...[
            Text('Tip', style: context.text.titleSmall),
            const SizedBox(height: 8),
            WrapChips<int>(
              values: const [0, 10, 15, 20],
              selected: _tipPercent,
              labelOf: (p) => p == 0
                  ? 'None'
                  : '$p% · ${context.money((due * p / 100).round())}',
              onSelected: (p) => setState(() => _tipPercent = p),
            ),
            const SizedBox(height: 16),
          ],
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                AmountRow(
                  isCash ? 'Received' : 'Amount',
                  context.money(_amount),
                  strong: true,
                ),
                if (_tip > 0) AmountRow('Tip', context.money(_tip)),
                if (isCash && _amount > 0)
                  AmountRow(
                    change >= 0 ? 'Change' : 'Missing',
                    context.money(change.abs()),
                    color: change >= 0
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (isCash) ...[
            Row(
              spacing: 8,
              children: [
                for (final (label, cents) in [
                  ('Exact', due),
                  for (final note in [10, 20, 50])
                    (
                      '${context.watch<PreferencesCubit>().state.currency.symbol}$note',
                      note * 100,
                    ),
                ])
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: () => setState(() => _typed = cents),
                      child: Text(label),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Keypad(
            cents: _typed ?? 0,
            onChanged: (c) => setState(() => _typed = c),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: isValid && !_saving ? _pay : null,
          child: Text(
            _saving
                ? 'Saving'
                : isPartial
                ? 'Take ${context.money(_amount)} and split'
                : 'Complete sale',
          ),
        ),
      ),
    );
  }
}
