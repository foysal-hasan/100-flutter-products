import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/rule.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import '../widgets/rule_tile.dart';

class RuleEditPage extends StatefulWidget {
  const RuleEditPage({super.key, this.existing, this.goalId});

  final SaveRule? existing;
  final String? goalId;

  @override
  State<RuleEditPage> createState() => _RuleEditPageState();
}

class _RuleEditPageState extends State<RuleEditPage> {
  late final SaveRule? _existing = widget.existing;
  late RuleKind _kind = _existing?.kind ?? RuleKind.schedule;
  late String? _goalId = _existing?.goalId ?? widget.goalId;
  late final _amount = TextEditingController(
    text: _existing == null || _existing.kind == RuleKind.roundUp
        ? null
        : _existing.amount.toStringAsFixed(2),
  );
  late final _label = TextEditingController(text: _existing?.label);
  late final _step = TextEditingController(
    text: _existing == null || _existing.step == 0
        ? null
        : _existing.step.toStringAsFixed(2),
  );
  late Cadence _cadence = _existing?.cadence ?? Cadence.monthly;
  late DateTime _nextOn =
      _existing?.nextOn ?? DateTime.now().dateOnly.add(const Duration(days: 1));
  late double _unit = _existing?.kind == RuleKind.roundUp
      ? _existing!.amount
      : 1;
  late int _multiplier = _existing?.multiplier ?? 1;

  @override
  void dispose() {
    _amount.dispose();
    _label.dispose();
    _step.dispose();
    super.dispose();
  }

  SaveRule get _draft => SaveRule(
    id: _existing?.id ?? newId(),
    goalId: _goalId ?? '',
    kind: _kind,
    amount: _kind == RuleKind.roundUp ? _unit : MoneyField.parse(_amount.text),
    label: _label.text.trim(),
    cadence: _cadence,
    nextOn: _kind == RuleKind.schedule ? _nextOn.dateOnly : null,
    anchorDay: _existing?.nextOn?.isSameDay(_nextOn) ?? false
        ? _existing!.anchorDay
        : _nextOn.day,
    step: _kind == RuleKind.schedule ? MoneyField.parse(_step.text) : 0,
    multiplier: _kind == RuleKind.roundUp ? _multiplier : 1,
    paused: _existing?.paused ?? false,
  );

  void _save() {
    final cubit = context.store<SaveRule>();
    _existing == null ? cubit.add(_draft) : cubit.update(_draft);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final goals = context
        .watchAll<Goal>()
        .where((g) => g.isActive || g.id == _goalId)
        .toList();
    final symbol = context.prefs.symbol;
    final draft = _draft;
    return FormPage(
      title: _existing == null ? 'New rule' : 'Edit rule',
      submitLabel: 'Save rule',
      onSubmit: _save,
      actions: [
        if (_existing case final rule?)
          IconButton(
            tooltip: 'Delete rule',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(rule, 'Rule deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 4),
      ],
      children: [
        if (_existing == null)
          for (final kind in RuleKind.values)
            AppCard(
              padding: const EdgeInsets.all(14),
              color: kind == _kind
                  ? context.colors.primary.withValues(alpha: 0.12)
                  : null,
              onTap: () => setState(() => _kind = kind),
              child: Row(
                spacing: 12,
                children: [
                  Icon(ruleIcon(kind), color: context.colors.primary),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kind.label, style: context.text.titleSmall),
                        Text(kind.hint, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Icon(
                    kind == _kind
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: context.colors.primary,
                  ),
                ],
              ),
            ),
        DropdownButtonFormField<String>(
          initialValue: goals.any((g) => g.id == _goalId) ? _goalId : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Into which pot?'),
          validator: Validators.required,
          items: [
            for (final g in goals)
              DropdownMenuItem(value: g.id, child: Text(g.name)),
          ],
          onChanged: (v) => setState(() => _goalId = v),
        ),
        ...switch (_kind) {
          RuleKind.schedule => [
            MoneyField(
              controller: _amount,
              fieldKey: const ValueKey('rule_amount'),
              label: 'Amount',
              symbol: symbol,
              onChanged: (_) => setState(() {}),
            ),
            ChoiceChips<Cadence>(
              values: Cadence.values,
              selected: _cadence,
              labelOf: (c) => c.label,
              onSelected: (c) => setState(() => _cadence = c),
            ),
            DateField(
              label: 'Next deposit',
              value: _nextOn,
              first: DateTime.now().dateOnly,
              onChanged: (d) => setState(() => _nextOn = d),
            ),
            MoneyField(
              controller: _step,
              label: 'Raise it every time by (optional)',
              symbol: symbol,
              optional: true,
              allowZero: true,
              onChanged: (_) => setState(() {}),
            ),
            if (draft.amount > 0)
              Notice(
                draft
                    .preview(3)
                    .map((d) => '${Fmt.dayMonth(d.$1)}: ${context.money(d.$2)}')
                    .join('\n'),
                icon: Icons.event_repeat_rounded,
              ),
          ],
          RuleKind.roundUp => [
            Text('Round up to the next', style: context.text.titleSmall),
            ChoiceChips<double>(
              values: const [1, 5, 10],
              selected: _unit,
              labelOf: (u) => context.money(u, decimals: 0),
              onSelected: (u) => setState(() => _unit = u),
            ),
            Text('Multiply the change', style: context.text.titleSmall),
            ChoiceChips<int>(
              values: const [1, 2, 3, 5],
              selected: _multiplier,
              labelOf: (m) => m == 1 ? 'Off' : 'Times $m',
              onSelected: (m) => setState(() => _multiplier = m),
            ),
            Notice(
              'Something for ${context.money(3.40)} saves ${context.money(draft.spareChange(3.40))}',
              icon: Icons.toll_rounded,
            ),
          ],
          RuleKind.habit => [
            TextFormField(
              key: const ValueKey('rule_label'),
              controller: _label,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'What do you skip?'),
              validator: Validators.required,
            ),
            MoneyField(
              controller: _amount,
              fieldKey: const ValueKey('rule_amount'),
              label: 'What it usually costs',
              symbol: symbol,
            ),
            const Notice(
              'You get a button on the Autosave tab to tap each time',
            ),
          ],
        },
      ],
    );
  }
}
