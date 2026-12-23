import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/schedule.dart';
import '../widgets/habit_look_picker.dart';
import '../widgets/habit_visuals.dart';
import '../widgets/schedule_field.dart';
import 'habit_page.dart';

/// Creates a habit, or edits [habit]. [draft] prefills a new one.
class HabitFormPage extends StatefulWidget {
  const HabitFormPage({super.key, this.habit, this.draft});

  final Habit? habit;
  final Habit? draft;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _form = GlobalKey<FormState>();
  late final Habit? _base = widget.habit ?? widget.draft;
  late final _name = TextEditingController(text: _base?.name);
  late final _unit = TextEditingController(text: _base?.unit);
  late final _cue = TextEditingController(text: _base?.cue);
  late final _target = TextEditingController(text: '${_base?.target ?? 1}');
  late HabitIcon _icon = _base?.icon ?? HabitIcon.walk;
  late int _color = _base?.color ?? HabitLookPicker.colors.first;
  late HabitKind _kind = _base?.kind ?? HabitKind.check;
  late Schedule _schedule = _base?.schedule ?? Schedule.daily;
  late DayPart _part = _base?.part ?? DayPart.anytime;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _cue.dispose();
    _target.dispose();
    super.dispose();
  }

  void _save(DateTime today) {
    if (!_form.currentState!.validate()) return;
    if (_schedule.type == ScheduleType.weekdays && _schedule.days.isEmpty) {
      return context.toast('Choose at least one day');
    }
    final cubit = context.read<CollectionCubit<Habit>>();
    final existing = widget.habit;
    final habit = Habit(
      id: _base?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      color: _color,
      kind: _kind,
      target: _kind == HabitKind.check ? 1 : int.parse(_target.text.trim()),
      unit: _kind == HabitKind.check ? '' : _unit.text.trim(),
      schedule: _schedule,
      part: _part,
      cue: _cue.text.trim(),
      createdAt: existing?.createdAt ?? today,
      log: existing?.log ?? const {},
      skips: existing?.skips ?? const {},
      position: existing?.position ?? cubit.items.length,
      archived: existing?.archived ?? false,
    );
    if (existing != null) {
      cubit.update(habit);
      return context.pop<void>();
    }
    cubit.add(habit);
    Navigator.of(context)
      ..popUntil((route) => route.isFirst)
      ..push<void>(
        MaterialPageRoute(builder: (_) => HabitPage(habitId: habit.id)),
      );
  }

  String? _validateTarget(String? value) {
    final error = Validators.number(
      min: _kind == HabitKind.limit ? 0 : 1,
      max: 10000,
    )(value);
    if (error != null) return error;
    return int.tryParse(value!.trim()) == null ? 'Use a whole number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'New habit' : 'Edit habit'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => _save(today),
          child: const Text('Save habit'),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 40,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Habit'),
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _cue,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Trigger',
                hintText: 'After brushing my teeth',
              ),
            ),
            const FieldLabel('Goal'),
            RadioGroup<HabitKind>(
              groupValue: _kind,
              onChanged: (kind) => setState(() => _kind = kind!),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final kind in HabitKind.values)
                      RadioListTile<HabitKind>(
                        value: kind,
                        title: Text(kind.label),
                        subtitle: Text(kind.hint),
                      ),
                  ],
                ),
              ),
            ),
            if (_kind != HabitKind.check) ...[
              const SizedBox(height: Gap.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _target,
                      keyboardType: TextInputType.number,
                      validator: _validateTarget,
                      decoration: InputDecoration(
                        labelText: _kind == HabitKind.limit
                            ? 'At most'
                            : 'Amount',
                      ),
                    ),
                  ),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: TextFormField(
                      controller: _unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        hintText: 'pages',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const FieldLabel('How often'),
            ScheduleField(
              value: _schedule,
              onChanged: (schedule) => setState(() => _schedule = schedule),
            ),
            const FieldLabel('Part of the day'),
            ChoiceChips<DayPart>(
              values: DayPart.values,
              selected: _part,
              labelOf: (p) => p.label,
              onSelected: (p) => setState(() => _part = p),
            ),
            HabitLookPicker(
              icon: _icon,
              color: _color,
              onIcon: (icon) => setState(() => _icon = icon),
              onColor: (color) => setState(() => _color = color),
            ),
          ],
        ),
      ),
    );
  }
}
