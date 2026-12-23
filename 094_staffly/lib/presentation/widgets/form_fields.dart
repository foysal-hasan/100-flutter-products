import 'package:staffly/core/core.dart';

/// Scrolling form with the submit button pinned to the bottom.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.submitLabel,
    required this.onSubmit,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          for (final child in children)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
        ],
      ),
    ),
    bottomNavigationBar: BottomBar(
      child: FilledButton(onPressed: onSubmit, child: Text(submitLabel)),
    ),
  );
}

/// Raised action area that stays above the keyboard.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      border: Border(top: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      ),
    ),
  );
}

/// Read-only field that opens a picker.
class TapField extends StatelessWidget {
  const TapField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(9),
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, suffixIcon: Icon(icon)),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.yearsBack = 2,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  /// How far back a date can be chosen.
  final int yearsBack;

  @override
  Widget build(BuildContext context) => TapField(
    label: label,
    value: Fmt.date(value),
    icon: Icons.event_outlined,
    onTap: () async {
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: value,
        firstDate: DateTime(now.year - yearsBack),
        lastDate: DateTime(now.year + 5),
      );
      if (picked != null) onChanged(picked);
    },
  );
}

/// Required dropdown.
class PickerField<T> extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    key: ValueKey((label, value)),
    initialValue: options.containsKey(value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final MapEntry(:key, :value) in options.entries)
        DropdownMenuItem<T>(
          value: key,
          child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: onChanged,
    validator: (v) => v == null ? 'Choose one' : null,
  );
}

/// Single choice that wraps, so the selection is always visible.
class WrapChips<T> extends StatelessWidget {
  const WrapChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final value in values)
        ChoiceChip(
          label: Text(
            labelOf(value),
            style: TextStyle(
              color: value == selected
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}

class AmountField extends StatelessWidget {
  const AmountField({super.key, required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label),
    validator: Validators.number(min: 0, max: 1e6),
  );
}

/// Whole number between [min] and [max].
class CountField extends StatelessWidget {
  const CountField({
    super.key,
    required this.controller,
    required this.label,
    this.min = 0,
    this.max = 100000,
    this.maxMessage,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final int min;
  final int max;
  final String? maxMessage;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: label),
    onChanged: onChanged,
    validator: (text) {
      final value = int.tryParse(text?.trim() ?? '');
      if (value == null || value < min) {
        return min > 0 ? 'Enter at least $min' : 'Enter a whole number';
      }
      return value > max ? maxMessage ?? 'At most $max' : null;
    },
  );
}
