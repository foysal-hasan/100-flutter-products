import 'package:habitloop/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/habit.dart';
import '../../domain/schedule.dart';
import '../widgets/habit_visuals.dart';

class ChallengeFormPage extends StatefulWidget {
  const ChallengeFormPage({super.key, this.habitId, this.template});

  final String? habitId;

  /// A finished challenge to repeat.
  final Challenge? template;

  @override
  State<ChallengeFormPage> createState() => _ChallengeFormPageState();
}

class _ChallengeFormPageState extends State<ChallengeFormPage> {
  static const _lengths = [7, 14, 21, 30, 66];

  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.template?.title);
  late final _reward = TextEditingController(text: widget.template?.reward);
  late String? _habitId = widget.habitId;
  late int _days = widget.template?.days ?? 21;
  bool _startToday = true;

  /// Share of the possible days that must be done.
  double _share = 0.9;

  @override
  void dispose() {
    _title.dispose();
    _reward.dispose();
    super.dispose();
  }

  DateTime _start(DateTime today) => _startToday
      ? today
      : DateTime(today.year, today.month, today.day + 8 - today.weekday);

  /// Most successes the period allows, and the goal taken from it.
  ({int possible, int goal}) _numbers(Habit habit, DateTime today) {
    var possible = possibleDays(habit, _start(today), _days);
    // With a weekly quota, asking for more than the quota would be unfair.
    if (habit.schedule.type == ScheduleType.perWeek) {
      possible = (_days * habit.schedule.frequency).ceil();
    }
    final goal = (possible * _share).round().clamp(1, possible);
    return (possible: possible, goal: goal);
  }

  void _save(Habit habit, DateTime today) {
    if (!_form.currentState!.validate()) return;
    final title = _title.text.trim();
    context.read<CollectionCubit<Challenge>>().add(
      Challenge(
        id: newId(),
        habitId: habit.id,
        title: title.isEmpty ? '$_days days: ${habit.name}' : title,
        start: _start(today),
        days: _days,
        goal: _numbers(habit, today).goal,
        reward: _reward.text.trim(),
      ),
    );
    context
      ..pop<void>()
      ..toast('Challenge accepted');
  }

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final habits = activeHabits(
      context.watch<CollectionCubit<Habit>>().state.items,
    );
    final habit = habits.where((h) => h.id == _habitId).firstOrNull;
    final numbers = habit == null ? null : _numbers(habit, today);
    return Scaffold(
      appBar: AppBar(title: const Text('New challenge')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton(
          onPressed: habit == null ? null : () => _save(habit, today),
          child: const Text('Accept challenge'),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            DropdownButtonFormField<String>(
              initialValue: habit?.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Habit'),
              items: [
                for (final h in habits)
                  DropdownMenuItem(value: h.id, child: Text(h.name)),
              ],
              onChanged: (id) => setState(() => _habitId = id),
            ),
            const FieldLabel('How long'),
            ChoiceChips<int>(
              values: ({..._lengths, _days}.toList())..sort(),
              selected: _days,
              labelOf: (d) => '$d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const FieldLabel('Start'),
            ChoiceChips<bool>(
              values: const [true, false],
              selected: _startToday,
              labelOf: (v) => v ? 'Today' : 'Next Monday',
              onSelected: (v) => setState(() => _startToday = v),
            ),
            const FieldLabel('How strict'),
            Slider(
              value: _share,
              min: 0.5,
              divisions: 10,
              semanticFormatterCallback: Fmt.percent,
              onChanged: (v) => setState(() => _share = v),
            ),
            Text(
              numbers == null
                  ? 'Choose a habit to see the goal.'
                  : numbers.goal == numbers.possible
                  ? 'All ${numbers.goal} times, without a miss.'
                  : '${numbers.goal} of ${numbers.possible} times. ${switch (numbers.possible - numbers.goal) {
                      1 => 'One miss is fine.',
                      final n => '$n misses are fine.',
                    }}',
              style: context.text.bodyLarge,
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name (optional)'),
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _reward,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Reward (optional)',
                hintText: 'What will you treat yourself to?',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
