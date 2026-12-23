import 'dart:math' as math;

import 'package:loanlens/core/core.dart';

import 'kit.dart';

/// Slider whose value can also be typed exactly.
class ValueSlider extends StatelessWidget {
  const ValueSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.divisions,
    this.unit,
    this.curved = false,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double value) format;
  final ValueChanged<double> onChanged;
  final int? divisions;

  /// Suffix in the exact-entry dialog, for example `%`.
  final String? unit;

  /// Gives small values more room on the track.
  final bool curved;

  double get _position {
    final share = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return curved ? math.sqrt(share) : share;
  }

  double _valueAt(double position) {
    final share = curved ? position * position : position;
    final raw = min + share * (max - min);
    final step = divisions == null ? 0 : (max - min) / divisions!;
    return step == 0
        ? raw
        : (min + ((raw - min) / step).round() * step).clamp(min, max);
  }

  Future<void> _type(BuildContext context) async {
    final result = await context.sheet<double>(
      (_) => _ExactForm(
        label: label,
        value: value,
        min: min,
        max: max,
        unit: unit,
        format: format,
      ),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodyLarge)),
          Tooltip(
            message: 'Type an exact value',
            child: Material(
              color: context.colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _type(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Text(
                    format(value),
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      SliderTheme(
        data: SliderThemeData(
          trackHeight: 6,
          overlayShape: SliderComponentShape.noOverlay,
          tickMarkShape: SliderTickMarkShape.noTickMark,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Slider(
            value: _position,
            semanticFormatterCallback: (p) => format(_valueAt(p)),
            onChanged: (p) => onChanged(_valueAt(p)),
          ),
        ),
      ),
    ],
  );
}

class _ExactForm extends StatefulWidget {
  const _ExactForm({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.format,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String? unit;
  final String Function(double value) format;

  @override
  State<_ExactForm> createState() => _ExactFormState();
}

class _ExactFormState extends State<_ExactForm> {
  final _form = GlobalKey<FormState>();
  late final _field = TextEditingController(
    text: widget.value % 1 == 0
        ? widget.value.toStringAsFixed(0)
        : widget.value.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      context.pop(MoneyField.parse(_field.text));
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(widget.label, style: context.text.headlineSmall),
        TextFormField(
          key: const ValueKey('exact_value'),
          controller: _field,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onFieldSubmitted: (_) => _save(),
          validator: Validators.number(min: widget.min, max: widget.max),
          decoration: InputDecoration(
            suffixText: widget.unit,
            helperText:
                'From ${widget.format(widget.min)} to ${widget.format(widget.max)}',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Use this value')),
      ],
    ),
  );
}
