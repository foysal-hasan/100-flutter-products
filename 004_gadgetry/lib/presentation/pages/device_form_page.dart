import 'package:gadgetry/core/core.dart';

import '../../domain/device.dart';
import '../../domain/gadget.dart';

/// Registers a device bought elsewhere, or edits [existing].
class DeviceFormPage extends StatefulWidget {
  const DeviceFormPage({super.key, this.existing});

  final Device? existing;

  @override
  State<DeviceFormPage> createState() => _DeviceFormPageState();
}

class _DeviceFormPageState extends State<DeviceFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _serial = TextEditingController(text: widget.existing?.serial);
  late final _price = TextEditingController(
    text: widget.existing?.price.toStringAsFixed(2),
  );
  late GadgetKind _kind = widget.existing?.kind ?? GadgetKind.phone;
  late DateTime _bought =
      widget.existing?.purchasedAt ?? DateTime.now().dateOnly;

  static const _kinds = {
    GadgetKind.phone: 'Phone',
    GadgetKind.laptop: 'Laptop',
    GadgetKind.headphones: 'Headphones',
    GadgetKind.speaker: 'Speaker',
    GadgetKind.watch: 'Watch',
    GadgetKind.camera: 'Camera',
  };

  @override
  void dispose() {
    _name.dispose();
    _serial.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _bought,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _bought = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final devices = context.read<CollectionCubit<Device>>();
    final device = Device(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
      serial: _serial.text.trim().toUpperCase(),
      purchasedAt: _bought,
      price: double.parse(_price.text.trim()),
    );
    final isSaved = widget.existing == null
        ? await devices.add(device)
        : await devices.update(device);
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('${device.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.existing == null ? 'Register a device' : 'Edit device',
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'For devices you bought elsewhere. We track two years of warranty '
            'from the day of purchase.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Type'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final MapEntry(key: kind, value: label) in _kinds.entries)
                ChoiceChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      color: kind == _kind
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: kind == _kind,
                  onSelected: (_) => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            key: const ValueKey('name'),
            controller: _name,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Model name'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('serial'),
            controller: _serial,
            validator: validateSerial,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Serial number',
              helperText: 'On the box or in the device settings',
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('price'),
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.number(min: 1, max: 20000),
            decoration: const InputDecoration(
              labelText: 'Price paid',
              prefixText: r'$ ',
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            onTap: _pickDate,
            child: Row(
              children: [
                Expanded(
                  child: Text('Bought on', style: context.text.bodyLarge),
                ),
                Text(Fmt.date(_bought), style: context.text.titleSmall),
              ],
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save device')),
    ),
  );
}
