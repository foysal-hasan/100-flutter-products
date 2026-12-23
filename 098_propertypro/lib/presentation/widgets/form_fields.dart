import 'package:propertypro/core/core.dart';

class NumberField extends StatelessWidget {
  const NumberField(
    this.controller,
    this.label,
    this.min,
    this.max, {
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    validator: Validators.number(min: min, max: max),
    decoration: InputDecoration(labelText: label, errorMaxLines: 3),
  );
}

class PickerField extends StatelessWidget {
  const PickerField(
    this.label,
    this.value,
    this.options,
    this.onChanged, {
    super.key,
  });

  final String label;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final MapEntry(:key, value: text) in options.entries)
        DropdownMenuItem(
          value: key,
          child: Text(text, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (v) => onChanged(v!),
  );
}
