import 'package:flutter/services.dart';
import 'package:parcelo/core/core.dart';

import '../../domain/quote.dart';

/// Preset boxes plus exact weight and sides.
class SizePicker extends StatelessWidget {
  const SizePicker({super.key, required this.size, required this.onChanged});

  static const presets = [
    ('Envelope', ParcelSize(grams: 250, length: 35, width: 25, height: 2)),
    ('Small', ParcelSize(grams: 1000, length: 30, width: 20, height: 12)),
    ('Medium', ParcelSize(grams: 4000, length: 45, width: 35, height: 20)),
    ('Large', ParcelSize(grams: 12000, length: 70, width: 50, height: 40)),
  ];

  final ParcelSize size;
  final ValueChanged<ParcelSize> onChanged;

  Future<void> _edit(BuildContext context) async {
    final custom = await context.sheet<ParcelSize>(
      (_) => _SizeSheet(size: size),
    );
    if (custom != null) onChanged(custom);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        spacing: 8,
        children: [
          for (final (i, (name, preset)) in presets.indexed)
            Expanded(
              child: _Preset(
                name: name,
                iconSize: 18.0 + i * 6,
                isSelected: preset == size,
                onTap: () => onChanged(preset),
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        onTap: () => _edit(context),
        child: Row(
          children: [
            const Icon(Icons.straighten_rounded, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${size.length} x ${size.width} x ${size.height} cm, '
                '${(size.grams / 1000).toStringAsFixed(size.grams % 100 == 0 ? 1 : 2)} kg',
                style: context.text.titleSmall,
              ),
            ),
            Text(
              'Edit',
              style: context.text.labelLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    ],
  );
}

class _Preset extends StatelessWidget {
  const _Preset({
    required this.name,
    required this.iconSize,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final double iconSize;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        height: 82,
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary.withValues(alpha: 0.12)
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? context.colors.primary
                : context.colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Icon(
                  name == 'Envelope'
                      ? Icons.mail_outline_rounded
                      : Icons.inventory_2_outlined,
                  size: name == 'Envelope' ? 24 : iconSize,
                  color: context.colors.primary,
                ),
              ),
            ),
            Text(name, maxLines: 1, style: context.text.labelMedium),
            const SizedBox(height: 9),
          ],
        ),
      ),
    ),
  );
}

class _SizeSheet extends StatefulWidget {
  const _SizeSheet({required this.size});

  final ParcelSize size;

  @override
  State<_SizeSheet> createState() => _SizeSheetState();
}

class _SizeSheetState extends State<_SizeSheet> {
  final _form = GlobalKey<FormState>();
  late final _fields = {
    'Length': TextEditingController(text: '${widget.size.length}'),
    'Width': TextEditingController(text: '${widget.size.width}'),
    'Height': TextEditingController(text: '${widget.size.height}'),
  };
  late final _grams = TextEditingController(text: '${widget.size.grams}');

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    _grams.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    int side(String name) => int.parse(_fields[name]!.text);
    context.pop(
      ParcelSize(
        grams: int.parse(_grams.text),
        length: side('Length'),
        width: side('Width'),
        height: side('Height'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Measure your parcel', style: context.text.titleLarge),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            for (final MapEntry(key: name, value: field) in _fields.entries)
              Expanded(child: _field(field, name, 'cm', 1, 400)),
          ],
        ),
        _field(_grams, 'Weight', 'g', 10, 100000),
        FilledButton(onPressed: _save, child: const Text('Use this size')),
      ],
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String unit,
    int min,
    int max,
  ) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    validator: Validators.number(min: min, max: max),
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      errorMaxLines: 2,
    ),
  );
}
