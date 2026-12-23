import 'package:currencygo/core/core.dart';

import '../../domain/payment.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';

/// Creates or edits a way to pay and its fees.
class OptionFormPage extends StatefulWidget {
  const OptionFormPage({super.key, this.existing});

  final PaymentOption? existing;

  @override
  State<OptionFormPage> createState() => _OptionFormPageState();
}

class _OptionFormPageState extends State<OptionFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _fee = TextEditingController(
    text: '${widget.existing?.feePercent ?? 0}',
  );
  late final _markup = TextEditingController(
    text: '${widget.existing?.markupPercent ?? 0}',
  );
  late final _fixed = TextEditingController(
    text: '${widget.existing?.fixedUsd ?? 0}',
  );
  late PaymentKind _kind = widget.existing?.kind ?? PaymentKind.card;

  @override
  void dispose() {
    for (final c in [_name, _fee, _markup, _fixed]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<PaymentOption>>();
    final option = PaymentOption(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
      feePercent: double.parse(_fee.text),
      markupPercent: double.parse(_markup.text),
      fixedUsd: double.parse(_fixed.text),
    );
    final saved = widget.existing == null
        ? await cubit.add(option)
        : await cubit.update(option);
    if (saved && mounted) context.pop<void>();
  }

  void _remove(PaymentOption option) {
    final cubit = context.read<CollectionCubit<PaymentOption>>()
      ..remove(option.id);
    showUndo(context, '${option.name} removed', () => cubit.add(option));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final settings = context.watch<SettingsCubit>();
    final isUsual = existing != null && settings.state.optionId == existing.id;
    const number = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'New way to pay' : existing.name),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            SegmentedButton<PaymentKind>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: PaymentKind.card, label: Text('Card')),
                ButtonSegment(value: PaymentKind.atm, label: Text('ATM')),
                ButtonSegment(
                  value: PaymentKind.cashDesk,
                  label: Text('Exchange'),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (v) => setState(() => _kind = v.first),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _name,
              maxLength: 28,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: Gap.sm),
            for (final (controller, label, helper, suffix, max) in [
              (
                _fee,
                'Foreign transaction fee',
                'Listed in your card terms, often 0 to 3%',
                '%',
                20,
              ),
              (
                _markup,
                'Rate markup',
                'How much worse the offered rate is than the market rate',
                '%',
                50,
              ),
              (_fixed, 'Flat fee', 'Per payment or withdrawal', 'USD', 100),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextFormField(
                  controller: controller,
                  keyboardType: number,
                  validator: Validators.number(min: 0, max: max),
                  decoration: InputDecoration(
                    labelText: label,
                    helperText: helper,
                    helperMaxLines: 2,
                    suffixText: suffix,
                  ),
                ),
              ),
            if (existing != null)
              Card(
                child: SwitchListTile(
                  title: const Text('My usual way to pay'),
                  subtitle: const Text(
                    'Used for converter fees and new spends',
                  ),
                  value: isUsual,
                  onChanged: isUsual
                      ? null
                      : (_) => settings.change(
                          settings.state.copyWith(optionId: existing.id),
                        ),
                ),
              ),
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Save')),
            if (existing != null && !isUsual)
              TextButton(
                onPressed: () => _remove(existing),
                child: Text(
                  'Remove',
                  style: TextStyle(color: context.colors.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
