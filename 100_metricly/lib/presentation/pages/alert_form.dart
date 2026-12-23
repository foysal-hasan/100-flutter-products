import 'package:metricly/core/core.dart';

import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../../domain/alert.dart';

/// Creates or edits an alert rule and previews how often it would fire.
class AlertForm extends StatefulWidget {
  const AlertForm({super.key, this.rule});

  final AlertRule? rule;

  @override
  State<AlertForm> createState() => _AlertFormState();
}

class _AlertFormState extends State<AlertForm> {
  final _form = GlobalKey<FormState>();
  late Metric _metric = widget.rule?.metric ?? Metric.revenue;
  late Condition _condition = widget.rule?.condition ?? Condition.drops;
  late Channel? _channel = widget.rule?.channel;
  late final _threshold = TextEditingController(
    text: widget.rule == null ? '20' : _text(widget.rule!.threshold / _factor),
  )..addListener(() => setState(() {}));

  /// Turns the typed number into the stored unit.
  double get _factor => _condition.isRelative || _metric.isPercent
      ? 0.01
      : _metric.isMoney
      ? 100
      : 1;

  static String _text(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2);

  @override
  void dispose() {
    _threshold.dispose();
    super.dispose();
  }

  AlertRule? get _draft {
    final value = double.tryParse(_threshold.text.trim().replaceAll(',', ''));
    return value == null
        ? null
        : AlertRule(
            id: widget.rule?.id ?? newId(),
            metric: _metric,
            condition: _condition,
            threshold: value * _factor,
            channel: _channel,
            isOn: widget.rule?.isOn ?? true,
          );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final rule = _draft!;
    context
      ..store<AlertRule>(
        rule,
        isNew: widget.rule == null,
        log:
            '${widget.rule == null ? 'added' : 'changed'} the alert '
            '"${rule.summary}"',
      )
      ..pop<void>()
      ..toast('Alert saved');
  }

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final draft = _draft;
    final fired = draft
        ?.hits(board.stats, Period.lastDays(30, board.lastDay))
        .length;
    final percent = _condition.isRelative || _metric.isPercent;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.lg,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.rule == null ? 'New alert' : 'Edit alert',
                  style: context.text.titleLarge,
                ),
              ),
              if (widget.rule != null)
                IconButton(
                  tooltip: 'Delete alert',
                  onPressed: () => context
                    ..removeWithUndo<AlertRule>(
                      widget.rule!,
                      'the alert "${widget.rule!.summary}"',
                    )
                    ..pop<void>(),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
          DropdownButtonFormField<Metric>(
            initialValue: _metric,
            decoration: const InputDecoration(labelText: 'Tell me when'),
            items: [
              for (final m in Metric.values)
                DropdownMenuItem(value: m, child: Text(m.label)),
            ],
            onChanged: (m) => setState(() => _metric = m!),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<Condition>(
                  initialValue: _condition,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Condition'),
                  items: [
                    for (final c in Condition.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (c) => setState(() => _condition = c!),
                ),
              ),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _threshold,
                  validator: Validators.number(min: 0.01),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Value',
                    prefixText: !percent && _metric.isMoney ? r'$ ' : null,
                    suffixText: percent ? '%' : null,
                  ),
                ),
              ),
            ],
          ),
          ChoiceChips<Channel?>(
            values: const [null, ...Channel.values],
            selected: _channel,
            labelOf: (c) => c?.label ?? 'All channels',
            onSelected: (c) => setState(() => _channel = c),
          ),
          Text(
            fired == null
                ? 'Enter a value to preview the rule.'
                : fired == 0
                ? 'It would not have fired in the last 30 days.'
                : 'It would have fired on $fired of the last 30 days.',
            style: context.text.bodyMedium?.copyWith(
              color: (fired ?? 0) > 10 ? context.colors.error : null,
            ),
          ),
          FilledButton(onPressed: _save, child: const Text('Save alert')),
        ],
      ),
    );
  }
}
