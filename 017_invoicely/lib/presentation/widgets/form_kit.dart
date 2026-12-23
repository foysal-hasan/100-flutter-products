import 'package:invoicely/core/core.dart';

/// Full-screen form with the submit button pinned to the bottom.
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.children,
    required this.submitLabel,
    required this.onSubmit,
    this.actions = const [],
    this.header,
  });

  final String title;
  final List<Widget> children;
  final String submitLabel;

  /// Runs only after every field validates.
  final VoidCallback onSubmit;
  final List<Widget> actions;

  /// Shown above the button, for running totals and form-level errors.
  final Widget? header;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title), actions: widget.actions),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: widget.children,
        ),
      ),
    ),
    bottomNavigationBar: BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          ?widget.header,
          FilledButton(
            onPressed: () {
              if (_form.currentState!.validate()) widget.onSubmit();
            },
            child: Text(widget.submitLabel),
          ),
        ],
      ),
    ),
  );
}

/// Pinned action area that stays above the keyboard and home indicator.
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

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    required this.symbol,
    this.fieldKey,
    this.max = 10000000,
    this.allowZero = false,
    this.optional = false,
    this.onChanged,
    this.dense = false,
  });

  final TextEditingController controller;
  final String label;
  final String symbol;
  final Key? fieldKey;
  final double max;
  final bool allowZero;
  final bool optional;
  final ValueChanged<String>? onChanged;
  final bool dense;

  static double parse(String text) =>
      ((double.tryParse(text.trim().replaceAll(',', '')) ?? 0) * 100).round() /
      100;

  String? _validate(String? value) {
    if (optional && (value ?? '').trim().isEmpty) return null;
    return Validators.number(min: allowZero ? 0 : 0.01, max: max)(value);
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    key: fieldKey,
    controller: controller,
    onChanged: onChanged,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: _validate,
    decoration: InputDecoration(
      labelText: label,
      prefixText: '$symbol ',
      isDense: dense,
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.compact = false,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;

  /// Leaves out the weekday, for fields that share a row.
  final bool compact;

  Future<void> _pick(BuildContext context) async {
    final lower = first ?? DateTime(value.year - 5);
    final upper = last ?? DateTime(value.year + 5, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: value.isBefore(lower) ? value : lower,
      lastDate: value.isAfter(upper) ? value : upper,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => _pick(context),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
      ),
      child: Text(Fmt.pattern(compact ? 'd MMM y' : 'EEE, d MMM y', value)),
    ),
  );
}
