import 'package:flutter/services.dart';
import 'package:fuelmate/core/core.dart';

/// Digits with a trailing unit.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.unit,
    this.helper,
    this.isWhole = false,
    this.isOptional = false,
    this.min = 0,
    this.max = 9999999,
    this.validator,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? unit;
  final String? helper;
  final bool isWhole;
  final bool isOptional;
  final num min;
  final num max;

  /// Runs after the range check.
  final String? Function(double value)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.numberWithOptions(decimal: !isWhole),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(isWhole ? r'\d' : r'[\d.]')),
    ],
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      helperText: helper,
      helperMaxLines: 2,
      errorMaxLines: 3,
    ),
    validator: (value) {
      if (isOptional && (value ?? '').trim().isEmpty) return null;
      final error = Validators.number(min: min, max: max)(value);
      return error ?? validator?.call(double.parse(value!.trim()));
    },
  );
}

/// Opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.isFutureAllowed = false,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool isFutureAllowed;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final last = isFutureAllowed ? DateTime(now.year + 20) : now;
    final date = await showDatePicker(
      context: context,
      initialDate: value.isAfter(last) ? last : value,
      firstDate: DateTime(now.year - 20),
      lastDate: last,
    );
    if (date == null) return;
    // Keeps the time so entries of one day stay in order.
    onChanged(
      DateTime(date.year, date.month, date.day, value.hour, value.minute),
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _pick(context),
    borderRadius: BorderRadius.circular(9),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_rounded, size: 19),
      ),
      child: Text(Fmt.date(value), maxLines: 1),
    ),
  );
}

/// Scrolling form with a save button pinned below it.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.onSave,
    required this.children,
    this.saveLabel = 'Save',
    this.onDelete,
    this.deleteLabel = 'Delete',
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSave;
  final String saveLabel;
  final VoidCallback? onDelete;
  final String deleteLabel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        if (onDelete != null)
          IconButton(
            tooltip: deleteLabel,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
    body: Form(
      key: formKey,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) => children[i],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: FilledButton(onPressed: onSave, child: Text(saveLabel)),
    ),
  );
}

/// Plain number text without trailing zeros, for prefilled fields.
String fieldNumber(num? value, {int decimals = 2}) {
  if (value == null) return '';
  final text = value.toStringAsFixed(decimals);
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}
