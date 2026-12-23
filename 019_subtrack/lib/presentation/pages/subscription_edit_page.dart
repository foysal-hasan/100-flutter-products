import 'package:subtrack/core/core.dart';

import '../../data/service_catalogue.dart';
import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';

class SubscriptionEditPage extends StatefulWidget {
  const SubscriptionEditPage({
    super.key,
    this.existing,
    this.template,
    this.name,
  });

  final Subscription? existing;
  final ServiceTemplate? template;
  final String? name;

  @override
  State<SubscriptionEditPage> createState() => _SubscriptionEditPageState();
}

class _SubscriptionEditPageState extends State<SubscriptionEditPage> {
  late final Subscription? _existing = widget.existing;
  late final _name = TextEditingController(
    text: _existing?.name ?? widget.template?.name ?? widget.name,
  );
  late final _price = TextEditingController(
    text: (_existing?.price ?? widget.template?.price)?.toStringAsFixed(2),
  );
  late final _yearly = TextEditingController(
    text: (_existing?.yearlyPrice ?? widget.template?.yearlyPrice)
        ?.toStringAsFixed(2),
  );
  late final _notice = TextEditingController(
    text: '${_existing?.noticeDays ?? widget.template?.noticeDays ?? 0}',
  );
  late final _note = TextEditingController(text: _existing?.note);
  late SubscriptionCategory _category =
      _existing?.category ??
      widget.template?.category ??
      SubscriptionCategory.video;
  late BillingCycle _cycle =
      _existing?.cycle ?? widget.template?.cycle ?? BillingCycle.monthly;
  late DateTime _firstBilled =
      _existing?.firstBilled ?? DateTime.now().dateOnly;
  late bool _trial = _existing?.hasTrial ?? false;
  late String? _cardId = _existing?.cardId;
  late final Set<String> _shared = {...?_existing?.sharedWith};

  @override
  void dispose() {
    for (final field in [_name, _price, _yearly, _notice, _note]) {
      field.dispose();
    }
    super.dispose();
  }

  void _setTrial(bool value) => setState(() {
    _trial = value;
    final now = DateTime.now().dateOnly;
    if (value && !_firstBilled.isAfter(now)) {
      _firstBilled = DateTime(now.year, now.month, now.day + 14);
    }
  });

  void _save() {
    final value = Subscription(
      id: _existing?.id ?? newId(),
      name: _name.text.trim(),
      category: _category,
      price: MoneyField.parse(_price.text),
      cycle: _cycle,
      firstBilled: _firstBilled.dateOnly,
      status: _existing?.status ?? SubscriptionStatus.active,
      priceChanges: _existing?.priceChanges ?? const [],
      history: _existing?.history ?? const [],
      hasTrial: _trial,
      noticeDays: int.parse(_notice.text.trim()),
      yearlyPrice: _cycle == BillingCycle.yearly || _yearly.text.trim().isEmpty
          ? null
          : MoneyField.parse(_yearly.text),
      cardId: _cardId,
      sharedWith: _shared.toList(),
      note: _note.text.trim(),
      replacedBy: _existing?.replacedBy,
    );
    final cubit = context.store<Subscription>();
    _existing == null ? cubit.add(value) : cubit.update(value);
    context
      ..pop<void>()
      ..toast('${value.name} saved');
  }

  @override
  Widget build(BuildContext context) {
    final people = context.watchAll<Person>();
    final symbol = context.prefs.symbol;
    return FormPage(
      title: _existing == null ? 'New subscription' : 'Edit subscription',
      submitLabel: 'Save subscription',
      onSubmit: _save,
      children: [
        Row(
          spacing: 14,
          children: [
            ServiceArt(
              name: _name.text.isEmpty ? 'New' : _name.text,
              category: _category,
              size: 56,
            ),
            Expanded(
              child: TextFormField(
                key: const ValueKey('sub_name'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: Validators.required,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: MoneyField(
                controller: _price,
                fieldKey: const ValueKey('sub_price'),
                label: _existing?.priceChanges.isNotEmpty ?? false
                    ? 'First price'
                    : 'Price',
                symbol: symbol,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: DropdownButtonFormField<BillingCycle>(
                initialValue: _cycle,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Billed'),
                items: [
                  for (final c in BillingCycle.values)
                    DropdownMenuItem(value: c, child: Text(c.label)),
                ],
                onChanged: (v) => setState(() => _cycle = v ?? _cycle),
              ),
            ),
          ],
        ),
        ChoiceChips<SubscriptionCategory>(
          values: SubscriptionCategory.values,
          selected: _category,
          labelOf: (c) => c.label,
          onSelected: (c) => setState(() => _category = c),
        ),
        Card(
          child: SwitchListTile(
            value: _trial,
            onChanged: _setTrial,
            title: const Text('Starts with a free trial'),
            subtitle: const Text('You are warned before the first charge'),
          ),
        ),
        DateField(
          label: _trial ? 'First charge after the trial' : 'First charge',
          value: _firstBilled,
          onChanged: (d) => setState(() => _firstBilled = d),
        ),
        _CardPicker(
          value: _cardId,
          onChanged: (v) => setState(() => _cardId = v),
        ),
        if (people.isNotEmpty) ...[
          Text('Shared with', style: context.text.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in people)
                FilterChip(
                  label: Text(
                    p.name,
                    style: TextStyle(
                      color: _shared.contains(p.id)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: _shared.contains(p.id),
                  onSelected: (on) => setState(
                    () => on ? _shared.add(p.id) : _shared.remove(p.id),
                  ),
                ),
            ],
          ),
        ],
        TextFormField(
          controller: _notice,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Notice to cancel',
            suffixText: 'days',
          ),
          validator: (v) => int.tryParse((v ?? '').trim()) == null
              ? 'Enter whole days'
              : Validators.number(min: 0, max: 90)(v),
        ),
        if (_cycle != BillingCycle.yearly)
          MoneyField(
            controller: _yearly,
            label: 'Price of the yearly plan (optional)',
            symbol: symbol,
            optional: true,
          ),
        TextFormField(
          controller: _note,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'How to cancel, plan name (optional)',
          ),
        ),
      ],
    );
  }
}

class _CardPicker extends StatelessWidget {
  const _CardPicker({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String?>(
    initialValue: context.watchAll<PaymentCard>().any((c) => c.id == value)
        ? value
        : null,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Paid with'),
    items: [
      const DropdownMenuItem(child: Text('Not set')),
      for (final c in context.watchAll<PaymentCard>())
        DropdownMenuItem(
          value: c.id,
          child: Text('${c.label} ending ${c.lastDigits}'),
        ),
    ],
    onChanged: onChanged,
  );
}
