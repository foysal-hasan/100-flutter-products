import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';

class ServiceFormPage extends StatefulWidget {
  const ServiceFormPage({super.key, this.service});

  final SalonService? service;

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.service?.name);
  late final _price = TextEditingController(
    text: widget.service == null
        ? ''
        : (widget.service!.cents / 100).toStringAsFixed(2),
  );
  late final _description = TextEditingController(
    text: widget.service?.description,
  );
  late final _aftercare = TextEditingController(
    text: widget.service?.aftercare,
  );
  late Category _category = widget.service?.category ?? Category.hair;
  late int _minutes = widget.service?.minutes ?? 60;

  @override
  void dispose() {
    for (final c in [_name, _price, _description, _aftercare]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final service = SalonService(
      id: widget.service?.id ?? newId(),
      name: _name.text.trim(),
      category: _category,
      minutes: _minutes,
      cents: (double.parse(_price.text.trim().replaceAll(',', '')) * 100)
          .round(),
      description: _description.text.trim(),
      aftercare: _aftercare.text.trim(),
      addOns: widget.service?.addOns ?? const [],
      isActive: widget.service?.isActive ?? true,
    );
    final cubit = context.read<CollectionCubit<SalonService>>();
    widget.service == null ? cubit.add(service) : cubit.update(service);
    context
      ..pop<void>()
      ..toast('${service.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.service == null ? 'New service' : 'Edit service'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextFormField(
            controller: _name,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<Category>(
            values: Category.values,
            selected: _category,
            labelOf: (c) => c.label,
            onSelected: (c) => setState(() => _category = c),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _price,
                  validator: Validators.number(min: 1, max: 5000),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    prefixText: r'$ ',
                  ),
                ),
              ),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _minutes,
                  decoration: const InputDecoration(labelText: 'Length'),
                  items: [
                    for (var m = 15; m <= 240; m += 15)
                      DropdownMenuItem(value: m, child: Text('$m min')),
                  ],
                  onChanged: (m) => setState(() => _minutes = m!),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _description,
            validator: Validators.required,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _aftercare,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Aftercare (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Existing bookings keep their price and length.',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save service')),
        ],
      ),
    ),
  );
}
