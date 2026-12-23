import 'package:satoshi_view/core/core.dart';

import '../../domain/plan.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';

/// Creates a savings plan, or edits [plan].
class PlanFormPage extends StatefulWidget {
  const PlanFormPage({super.key, this.plan, this.coinId, this.amount});

  final SavingsPlan? plan;

  /// Prefills from the simulator.
  final String? coinId;
  final double? amount;

  @override
  State<PlanFormPage> createState() => _PlanFormPageState();
}

class _PlanFormPageState extends State<PlanFormPage> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: (widget.plan?.amount ?? widget.amount)?.toStringAsFixed(0) ?? '50',
  );
  late String _coinId = widget.plan?.coinId ?? widget.coinId ?? 'BTC';
  late String? _walletId = widget.plan?.walletId;
  late PlanFrequency _frequency =
      widget.plan?.frequency ?? PlanFrequency.monthly;
  late DateTime _next = widget.plan?.nextDate ?? DateTime.now().dateOnly;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(String walletId) async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<SavingsPlan>>();
    final old = widget.plan;
    final keepsSchedule =
        old != null && old.frequency == _frequency && old.nextDate == _next;
    final plan = SavingsPlan(
      id: old?.id ?? newId(),
      coinId: _coinId,
      walletId: walletId,
      amount: double.parse(_amount.text.trim().replaceAll(',', '')),
      frequency: _frequency,
      start: keepsSchedule ? old.start : _next,
      nextDate: _next,
      isPaused: old?.isPaused ?? false,
    );
    final saved = await (old == null ? cubit.add(plan) : cubit.update(plan));
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _togglePause() async {
    final cubit = context.read<CollectionCubit<SavingsPlan>>();
    final next = widget.plan!.paused(!widget.plan!.isPaused, DateTime.now());
    if (!await cubit.update(next) || !mounted) return;
    context
      ..toast(next.isPaused ? 'Plan paused' : 'Plan resumed')
      ..pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<SavingsPlan>>();
    final plan = widget.plan!;
    if (!await cubit.remove(plan.id) || !mounted) return;
    context
      ..undoable('Plan deleted. Purchases stay.', () => cubit.add(plan))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final wallets = context.watchWallets();
    final walletId = _walletId ?? wallets.firstOrNull?.id;
    final plan = widget.plan;
    return Scaffold(
      appBar: AppBar(
        title: Text(plan == null ? 'New savings plan' : 'Edit plan'),
        actions: [
          if (plan != null) ...[
            IconButton(
              tooltip: plan.isPaused ? 'Resume plan' : 'Pause plan',
              onPressed: _togglePause,
              icon: Icon(
                plan.isPaused
                    ? Icons.play_circle_outline_rounded
                    : Icons.pause_circle_outline_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Delete plan',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: walletId == null
          ? const EmptyState(
              icon: Icons.wallet_outlined,
              title: 'Add a wallet first',
            )
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  TextFormField(
                    key: const ValueKey('amount'),
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: context.text.headlineMedium,
                    validator: Validators.number(min: 1, max: 100000),
                    decoration: const InputDecoration(
                      labelText: 'Each time I buy for',
                      prefixText: r'$ ',
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  ChoiceChips<PlanFrequency>(
                    values: PlanFrequency.values,
                    labelOf: (f) => f.label,
                    selected: _frequency,
                    onSelected: (f) => setState(() => _frequency = f),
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
                      if (id != null && mounted) setState(() => _coinId = id);
                    },
                  ),
                  const SizedBox(height: Gap.sm),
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
                        labelOf: (id) =>
                            wallets.firstWhere((w) => w.id == id).name,
                      );
                      if (id != null && mounted) setState(() => _walletId = id);
                    },
                  ),
                  const SizedBox(height: Gap.sm),
                  PickerRow(
                    label: 'Next purchase',
                    value: Fmt.date(_next),
                    leading: const Icon(Icons.event_outlined, size: 20),
                    onTap: () async {
                      final today = DateTime.now().dateOnly;
                      final day = await showDatePicker(
                        context: context,
                        initialDate: _next.isBefore(today) ? today : _next,
                        firstDate: today,
                        lastDate: DateTime(today.year + 1, today.month),
                      );
                      if (day != null && mounted) setState(() => _next = day);
                    },
                  ),
                  const SizedBox(height: Gap.lg),
                  Text(
                    'We remind you when a purchase is due. You buy on your '
                    'exchange and record it with one tap.',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.xl),
                  FilledButton(
                    onPressed: () => _save(walletId),
                    child: const Text('Save plan'),
                  ),
                ],
              ),
            ),
    );
  }
}
