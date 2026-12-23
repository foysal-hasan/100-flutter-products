import 'package:recordbox/core/core.dart';

const sleeveColors = [
  0xFFC2410C,
  0xFFB45309,
  0xFF166534,
  0xFF0F766E,
  0xFF1D4ED8,
  0xFF7E22CE,
  0xFFDB2777,
];

/// Text field with the form's spacing.
class LabeledField extends StatelessWidget {
  const LabeledField(
    this.controller,
    this.label, {
    super.key,
    this.isNumber = false,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool isNumber;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      textCapitalization: TextCapitalization.words,
      validator: validator,
      decoration: InputDecoration(labelText: label),
    ),
  );
}

/// Drop-down over [options], a value to label map.
class LabeledChoice<T> extends StatelessWidget {
  const LabeledChoice(
    this.label,
    this.value,
    this.options,
    this.onChanged, {
    super.key,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final MapEntry(key: option, value: text) in options.entries)
          DropdownMenuItem<T>(
            value: option,
            child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => onChanged(v as T),
    ),
  );
}

/// Swatches for the sleeve and label colour.
class ColorRow extends StatelessWidget {
  const ColorRow({super.key, required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 10,
    runSpacing: 8,
    children: [
      for (final color in {...sleeveColors, selected})
        Semantics(
          button: true,
          selected: color == selected,
          label: 'Sleeve colour',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onSelected(color),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(color),
              child: color == selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
    ],
  );
}
