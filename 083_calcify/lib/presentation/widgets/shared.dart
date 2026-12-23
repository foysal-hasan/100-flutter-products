import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/expression.dart';
import '../cubits/settings_cubit.dart';

/// Rounded tinted square holding an icon.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color, this.size = 44});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.colors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: tone, size: size * 0.5),
    );
  }
}

extension MathsStyle on TextStyle {
  /// Space Grotesk has no √ or π, so these come from a bundled fallback.
  TextStyle get maths => copyWith(fontFamilyFallback: const ['Symbols']);
}

extension CalculatorContext on BuildContext {
  /// Confirms a deletion and offers to take it back.
  void showUndo(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Adds [entry] to the history and drops entries past their keep time.
  void record(Calculation entry) {
    final cubit = read<CollectionCubit<Calculation>>();
    final keepDays = read<SettingsCubit>().state.keepDays;
    cubit.add(entry);
    for (final item in cubit.items) {
      if (item.isExpired(keepDays, DateTime.now())) cubit.remove(item.id);
    }
  }

  /// [value] in the user's number style, rounded to at most [decimals].
  String shown(double value, {int? decimals}) {
    final style = watch<SettingsCubit>().state.style;
    final text = style.decimals == null && decimals != null
        ? formatResult(double.parse(value.toStringAsFixed(decimals)))
        : formatResult(value);
    return style.apply(text).replaceFirst('-', '−');
  }
}

/// Text controllers for a page of number inputs, keyed by name.
mixin NumberInputs<T extends StatefulWidget> on State<T> {
  final _controllers = <String, TextEditingController>{};

  TextEditingController controllerOf(String key, String initial) =>
      _controllers.putIfAbsent(key, () => TextEditingController(text: initial));

  /// Null when the field is empty or not a number.
  double? numberOf(String key) {
    final text = _controllers[key]?.text ?? '';
    final value = double.tryParse(
      text.trim().replaceAll(',', '').replaceAll('−', '-'),
    );
    return value != null && value.isFinite ? value : null;
  }

  /// A non-negative amount in cents, or null.
  int? centsOf(String key) {
    final value = numberOf(key);
    return value == null || value < 0 || value > 1e12
        ? null
        : (value * 100).round();
  }

  Widget numberField(
    String key,
    String label, {
    String initial = '',
    String? suffix,
    String? prefix,
  }) => TextField(
    controller: controllerOf(key, initial),
    keyboardType: const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    ),
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix,
      prefixText: prefix,
    ),
  );

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

/// Scaffold shared by the tools: inputs above, answer below.
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: children,
    ),
  );
}

/// Large headline answer on the brand colour.
class AnswerCard extends StatelessWidget {
  const AnswerCard({
    super.key,
    required this.label,
    required this.value,
    this.detail,
  });

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onPrimary;
    return AppCard(
      color: context.colors.primary,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.bodyMedium?.copyWith(color: color)),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: context.text.displaySmall?.copyWith(color: color),
              ),
            ),
          ),
          if (detail != null)
            Text(
              detail!,
              style: context.text.bodyMedium?.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}

/// Label and value on one line.
class ResultRow extends StatelessWidget {
  const ResultRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      children: [
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}

/// Card of divided [ResultRow]s.
class ResultCard extends StatelessWidget {
  const ResultCard(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(indent: 16),
          row,
        ],
      ],
    ),
  );
}

/// At most ten bars sampled evenly from yearly [values], always with the last.
class YearBars extends StatelessWidget {
  const YearBars(this.values, {super.key});

  /// Amounts in cents; the first is today.
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final step = (values.length / 10).ceil();
    return BarChart(
      height: 150,
      points: [
        for (var i = (values.length - 1) % step; i < values.length; i += step)
          ChartPoint('$i', values[i] / 100),
      ],
      format: Fmt.compact,
    );
  }
}

/// Shown in place of an answer while inputs are missing or out of range.
class InputHint extends StatelessWidget {
  const InputHint(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: context.text.bodyLarge?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
