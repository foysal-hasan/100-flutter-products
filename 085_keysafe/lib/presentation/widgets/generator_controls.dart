import 'package:keysafe/core/core.dart';

import '../../domain/password.dart';

class PasswordControls extends StatelessWidget {
  const PasswordControls({
    super.key,
    required this.options,
    required this.onChanged,
  });

  final GeneratorOptions options;
  final ValueChanged<GeneratorOptions> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      LabelledSlider(
        label: 'Length',
        value: options.length,
        min: minPasswordLength,
        max: maxPasswordLength,
        onChanged: (v) => onChanged(options.copyWith(length: v)),
      ),
      OptionSwitch(
        'Lowercase (a-z)',
        options.lowercase,
        (v) => onChanged(options.copyWith(lowercase: v)),
      ),
      OptionSwitch(
        'Uppercase (A-Z)',
        options.uppercase,
        (v) => onChanged(options.copyWith(uppercase: v)),
      ),
      OptionSwitch(
        'Digits (0-9)',
        options.digits,
        (v) => onChanged(options.copyWith(digits: v)),
      ),
      OptionSwitch(
        'Symbols',
        options.symbols,
        (v) => onChanged(options.copyWith(symbols: v)),
      ),
      OptionSwitch(
        'Avoid lookalikes (I, l, 1, O, 0)',
        options.avoidLookalikes,
        (v) => onChanged(options.copyWith(avoidLookalikes: v)),
      ),
    ],
  );
}

class PassphraseControls extends StatelessWidget {
  const PassphraseControls({
    super.key,
    required this.options,
    required this.onChanged,
  });

  final PassphraseOptions options;
  final ValueChanged<PassphraseOptions> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabelledSlider(
        label: 'Words',
        value: options.words,
        min: 3,
        max: 10,
        onChanged: (v) => onChanged(options.copyWith(words: v)),
      ),
      ChoiceChips<String>(
        values: const ['-', '.', '_', ' '],
        selected: options.separator,
        labelOf: (s) => switch (s) {
          ' ' => 'Space',
          '-' => 'Dash',
          '.' => 'Dot',
          _ => 'Underscore',
        },
        onSelected: (s) => onChanged(options.copyWith(separator: s)),
      ),
      const SizedBox(height: 8),
      OptionSwitch(
        'Capital letters',
        options.isCapitalised,
        (v) => onChanged(options.copyWith(isCapitalised: v)),
      ),
      OptionSwitch(
        'Add a number',
        options.hasNumber,
        (v) => onChanged(options.copyWith(hasNumber: v)),
      ),
    ],
  );
}

class LabelledSlider extends StatelessWidget {
  const LabelledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: context.text.titleMedium)),
          Text('$value', style: context.text.titleLarge),
        ],
      ),
      Slider(
        value: value.toDouble(),
        min: min.toDouble(),
        max: max.toDouble(),
        onChanged: (v) {
          if (v.round() != value) onChanged(v.round());
        },
      ),
    ],
  );
}

class OptionSwitch extends StatelessWidget {
  const OptionSwitch(this.label, this.value, this.onChanged, {super.key});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: value,
    onChanged: onChanged,
  );
}
