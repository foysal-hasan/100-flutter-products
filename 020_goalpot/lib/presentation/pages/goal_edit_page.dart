import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/money.dart';
import '../pots.dart';
import '../widgets/cost_editor.dart';
import '../widgets/kit.dart';
import '../widgets/pot_jar.dart';

class GoalEditPage extends StatefulWidget {
  const GoalEditPage({super.key, this.existing});

  final Goal? existing;

  @override
  State<GoalEditPage> createState() => _GoalEditPageState();
}

class _GoalEditPageState extends State<GoalEditPage> {
  late final Goal? _existing = widget.existing;
  late final _name = TextEditingController(text: _existing?.name);
  late final _target = TextEditingController(
    text: _existing?.target.toStringAsFixed(2),
  );
  late final _note = TextEditingController(text: _existing?.note);
  late final _members = TextEditingController(
    text: _existing?.members.join(', '),
  );
  late final _costs = [
    for (final c in _existing?.costs ?? const <CostItem>[]) CostDraft(c),
  ];
  late String _icon = _existing?.icon ?? goalIcons.keys.first;
  late int _color = _existing?.color ?? goalColors.first;
  late DateTime _deadline = _existing?.deadline ?? addMonths(DateTime.now(), 6);
  late bool _locked = _existing?.locked ?? false;

  @override
  void dispose() {
    for (final field in [_name, _target, _note, _members]) {
      field.dispose();
    }
    for (final cost in _costs) {
      cost.dispose();
    }
    super.dispose();
  }

  /// The target follows the list as soon as it has prices.
  void _costsChanged() => setState(() {
    final sum = sumMoney(_costs.map((c) => c.value.amount));
    if (sum > 0) _target.text = sum.toStringAsFixed(2);
  });

  void _save() {
    final cubit = context.store<Goal>();
    final existing = _existing;
    final goal = Goal(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      color: _color,
      target: MoneyField.parse(_target.text),
      created: existing?.created ?? DateTime.now(),
      deadline: _deadline,
      note: _note.text.trim(),
      costs: [for (final c in _costs) c.value],
      members: {
        for (final name in _members.text.split(','))
          if (name.trim().isNotEmpty) name.trim(),
      }.toList(),
      locked: _locked,
      priority:
          existing?.priority ??
          cubit.items.fold(0, (m, g) => g.priority >= m ? g.priority + 1 : m),
      finishedOn: existing?.finishedOn,
    );
    existing == null ? cubit.add(goal) : cubit.update(goal);
    context
      ..pop<void>()
      ..toast(existing == null ? 'Pot started' : 'Pot updated');
  }

  @override
  Widget build(BuildContext context) {
    final symbol = context.prefs.symbol;
    final target = MoneyField.parse(_target.text);
    final months = daysBetween(DateTime.now(), _deadline) / 30.44;
    return FormPage(
      title: _existing == null ? 'New pot' : 'Edit pot',
      submitLabel: _existing == null ? 'Start saving' : 'Save changes',
      onSubmit: _save,
      header: target <= 0 || months <= 0 || _existing != null
          ? null
          : Text(
              'About ${context.money(months <= 1 ? target : target / months, decimals: 0)} a month',
              style: context.text.titleSmall,
            ),
      children: [
        Center(
          child: JarFill(
            ratio: 0.62,
            color: Color(_color),
            icon: goalIcons[_icon] ?? Icons.savings_rounded,
            height: 108,
          ),
        ),
        TextFormField(
          key: const ValueKey('goal_name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'What are you saving for?',
          ),
          validator: Validators.required,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: MoneyField(
                controller: _target,
                fieldKey: const ValueKey('goal_target'),
                label: 'Target',
                symbol: symbol,
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: DateField(
                label: 'By',
                value: _deadline,
                compact: true,
                first: _existing == null ? DateTime.now().dateOnly : null,
                last: DateTime(DateTime.now().year + 30),
                onChanged: (d) => setState(() => _deadline = d),
              ),
            ),
          ],
        ),
        CostEditor(costs: _costs, symbol: symbol, onChanged: _costsChanged),
        TextFormField(
          controller: _members,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Saving together with (optional)',
            helperText: 'Names, separated by commas',
          ),
        ),
        TextFormField(
          controller: _note,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Why it matters (optional)',
          ),
        ),
        Card(
          child: SwitchListTile(
            value: _locked,
            onChanged: (v) => setState(() => _locked = v),
            title: const Text('Lock it'),
            subtitle: const Text('Asks before money leaves early'),
          ),
        ),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final MapEntry(:key, :value) in goalIcons.entries)
              IconButton(
                tooltip: 'Icon $key',
                isSelected: key == _icon,
                style: IconButton.styleFrom(
                  backgroundColor: key == _icon
                      ? Color(_color).withValues(alpha: 0.18)
                      : null,
                ),
                onPressed: () => setState(() => _icon = key),
                icon: Icon(value),
              ),
          ],
        ),
        Wrap(
          children: [
            for (final (i, c) in goalColors.indexed)
              IconButton(
                tooltip: 'Colour ${i + 1}',
                onPressed: () => setState(() => _color = c),
                icon: Icon(
                  c == _color ? Icons.check_circle : Icons.circle,
                  color: Color(c),
                  size: 30,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
