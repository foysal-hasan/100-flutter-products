import 'package:currencygo/core/core.dart';

import '../../domain/payment.dart';
import '../../domain/trip.dart';
import '../cubits/settings_cubit.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import 'currency_picker_page.dart';

/// Logs or edits a purchase. The home value, fees included, is locked in.
class SpendFormPage extends StatefulWidget {
  const SpendFormPage({super.key, required this.trip, this.existing});

  final Trip trip;
  final Spend? existing;

  @override
  State<SpendFormPage> createState() => _SpendFormPageState();
}

class _SpendFormPageState extends State<SpendFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _amount = TextEditingController(text: _initialAmount());
  late final _note = TextEditingController(text: widget.existing?.note);
  late SpendCategory _category =
      widget.existing?.category ?? SpendCategory.food;
  late String _code = widget.existing?.code ?? widget.trip.code;
  late String _paidWith =
      widget.existing?.paidWith ?? context.read<SettingsCubit>().state.optionId;
  late DateTime _date = widget.existing?.date ?? DateTime.now();

  String _initialAmount() {
    final amount = widget.existing?.amount;
    if (amount == null) return '';
    return amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : '$amount';
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Cash left in the chosen currency, not counting the spend being edited.
  double get _cashLeft {
    final pocket = _pocket;
    if (pocket == null) return 0;
    final own = widget.existing;
    final refund = own != null && own.paidWith == cashId && own.code == _code
        ? own.amount
        : 0;
    return pocket.left + refund;
  }

  CashPocket? get _pocket => CashPocket.of(
    context.read<CollectionCubit<CashTopUp>>().items.where(
      (c) => c.tripId == widget.trip.id,
    ),
    context.read<CollectionCubit<Spend>>().items.where(
      (s) => s.tripId == widget.trip.id,
    ),
  ).where((p) => p.code == _code).firstOrNull;

  /// Cash uses the rate it was bought at; other options add their fees.
  double _usd(double amount) {
    final rate = context.currency(_code)?.rate ?? 0;
    if (rate == 0) return 0;
    if (_paidWith == cashId) {
      final effective = _pocket?.effectiveRate ?? 0;
      return amount / (effective == 0 ? rate : effective);
    }
    final option = context.read<CollectionCubit<PaymentOption>>().byId(
      _paidWith,
    );
    return option?.costOf(amount / rate) ?? amount / rate;
  }

  String? _checkAmount(String? text) {
    final value = double.tryParse(text?.trim() ?? '');
    if (value == null || value <= 0 || value >= 1e9) {
      return 'Enter a valid amount';
    }
    if (_paidWith == cashId && value > _cashLeft) {
      final currency = context.currency(_code);
      return 'You have ${currency?.format(_cashLeft) ?? 'less'} in cash';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 2),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) {
      setState(
        () => _date = DateTime(
          date.year,
          date.month,
          date.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Spend>>();
    final amount = double.parse(_amount.text.trim());
    final spend = Spend(
      id: widget.existing?.id ?? newId(),
      tripId: widget.trip.id,
      title: _title.text.trim(),
      amount: amount,
      code: _code,
      usd: (_usd(amount) * 100).round() / 100,
      category: _category,
      date: _date,
      paidWith: _paidWith,
      note: _note.text.trim(),
    );
    final saved = widget.existing == null
        ? await cubit.add(spend)
        : await cubit.update(spend);
    if (saved && mounted) context.pop<void>();
  }

  void _delete(Spend spend) {
    final cubit = context.read<CollectionCubit<Spend>>()..remove(spend.id);
    showUndo(context, '${spend.title} deleted', () => cubit.add(spend));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watchHome();
    final options = context.watch<CollectionCubit<PaymentOption>>().items.where(
      (o) => o.kind == PaymentKind.card || o.id == _paidWith,
    );
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    final existing = widget.existing;
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'Add spend' : 'Edit spend'),
        actions: [
          if (existing != null)
            IconButton(
              tooltip: 'Delete spend',
              onPressed: () => _delete(existing),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            TextFormField(
              controller: _amount,
              autofocus: existing == null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: context.text.headlineSmall,
              onChanged: (_) => setState(() {}),
              validator: _checkAmount,
              decoration: InputDecoration(
                labelText: 'Amount',
                helperText: amount > 0
                    ? '${home.ofUsd(_usd(amount))} with fees'
                    : 'Home value appears here',
                suffixIcon: TextButton.icon(
                  iconAlignment: IconAlignment.end,
                  onPressed: () => pickCurrency(
                    context,
                    title: 'Spend currency',
                    selected: _code,
                    onPicked: (v) => setState(() => _code = v),
                  ),
                  icon: const Icon(Icons.expand_more_rounded),
                  label: Text(_code),
                ),
              ),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'What was it?'),
            ),
            const SizedBox(height: Gap.sm),
            Text('Category', style: context.text.titleSmall),
            const SizedBox(height: Gap.sm),
            ChoiceChips<SpendCategory>(
              values: SpendCategory.values,
              selected: _category,
              labelOf: (c) => c.label,
              onSelected: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: Gap.lg),
            Text('Paid with', style: context.text.titleSmall),
            const SizedBox(height: Gap.sm),
            ChoiceChips<String>(
              values: [cashId, for (final o in options) o.id],
              selected: _paidWith,
              labelOf: (id) => context.paidWithLabel(id),
              onSelected: (v) => setState(() => _paidWith = v),
            ),
            const SizedBox(height: Gap.lg),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              onTap: _pickDate,
              child: RowTile(
                leading: const IconBadge(Icons.calendar_today_rounded),
                title: Fmt.weekday(_date),
                subtitle: 'Date of purchase',
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            const SizedBox(height: Gap.lg),
            TextField(
              controller: _note,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note, optional'),
            ),
            const SizedBox(height: Gap.sm),
            FilledButton(onPressed: _save, child: const Text('Save spend')),
          ],
        ),
      ),
    );
  }
}
