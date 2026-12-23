import 'habit.dart';
import 'schedule.dart';

/// Starting points offered to new users.
class HabitIdea {
  const HabitIdea(
    this.name,
    this.icon,
    this.color, {
    this.kind = HabitKind.check,
    this.target = 1,
    this.unit = '',
    this.schedule = Schedule.daily,
    this.part = DayPart.anytime,
    this.cue = '',
    this.why = '',
  });

  final String name;
  final HabitIcon icon;
  final int color;
  final HabitKind kind;
  final int target;
  final String unit;
  final Schedule schedule;
  final DayPart part;
  final String cue;
  final String why;

  Habit toHabit({
    required String id,
    required DateTime today,
    required int position,
  }) => Habit(
    id: id,
    name: name,
    icon: icon,
    color: color,
    kind: kind,
    target: target,
    unit: unit,
    schedule: schedule,
    part: part,
    cue: cue,
    createdAt: today,
    position: position,
  );
}

const habitLibrary = <String, List<HabitIdea>>{
  'Body': [
    HabitIdea(
      'Walk 30 minutes',
      HabitIcon.walk,
      0xFF16A34A,
      kind: HabitKind.amount,
      target: 30,
      unit: 'min',
      part: DayPart.afternoon,
      cue: 'After lunch',
      why: 'Clears the head for the second half of the day',
    ),
    HabitIdea(
      'Strength training',
      HabitIcon.gym,
      0xFFEA580C,
      schedule: Schedule.perWeek(3),
      why: 'Three short sessions beat one long one',
    ),
    HabitIdea(
      'Sleep by eleven',
      HabitIcon.sleep,
      0xFF4F46E5,
      part: DayPart.evening,
      cue: 'When the alarm says wind down',
      why: 'A fixed bedtime makes mornings easier',
    ),
  ],
  'Mind': [
    HabitIdea(
      'Ten quiet minutes',
      HabitIcon.meditate,
      0xFF0D9488,
      kind: HabitKind.amount,
      target: 10,
      unit: 'min',
      part: DayPart.morning,
      cue: 'Before the first coffee',
      why: 'Practice noticing before reacting',
    ),
    HabitIdea(
      'Three good things',
      HabitIcon.write,
      0xFFD97706,
      part: DayPart.evening,
      cue: 'In bed',
      why: 'Ends the day on what went well',
    ),
    HabitIdea(
      'Read 15 pages',
      HabitIcon.read,
      0xFF7C3AED,
      kind: HabitKind.amount,
      target: 15,
      unit: 'pages',
      part: DayPart.evening,
      why: 'About twenty books a year',
    ),
  ],
  'Focus': [
    HabitIdea(
      'No phone in the first hour',
      HabitIcon.phone,
      0xFFDB2777,
      part: DayPart.morning,
      why: 'Start with your own plan, not with messages',
    ),
    HabitIdea(
      'Study a language',
      HabitIcon.study,
      0xFF2563EB,
      schedule: Schedule.weekdays({1, 2, 3, 4, 5}),
      cue: 'On the train',
      why: 'Little and often is how words stick',
    ),
    HabitIdea(
      'Clear the desk',
      HabitIcon.clean,
      0xFF0284C7,
      schedule: Schedule.weekdays({1, 2, 3, 4, 5}),
      part: DayPart.evening,
      cue: 'Before closing the laptop',
      why: 'Tomorrow starts without friction',
    ),
  ],
  'Less of': [
    HabitIdea(
      'At most two coffees',
      HabitIcon.coffee,
      0xFF92400E,
      kind: HabitKind.limit,
      target: 2,
      unit: 'cups',
      why: 'Late caffeine costs deep sleep',
    ),
    HabitIdea(
      'Two hours of screens',
      HabitIcon.phone,
      0xFFBE123C,
      kind: HabitKind.limit,
      target: 2,
      unit: 'hours',
      part: DayPart.evening,
      why: 'Free evenings feel longer',
    ),
    HabitIdea(
      'No takeaway',
      HabitIcon.food,
      0xFFDC2626,
      kind: HabitKind.limit,
      target: 0,
      unit: 'orders',
      why: 'Good for the wallet too',
    ),
  ],
  'Home': [
    HabitIdea(
      'Water the plants',
      HabitIcon.plant,
      0xFF15803D,
      schedule: Schedule.interval(3),
      why: 'Every third day suits most of them',
    ),
    HabitIdea(
      'Note every expense',
      HabitIcon.money,
      0xFF0F766E,
      part: DayPart.evening,
      why: 'Seeing it is half of changing it',
    ),
  ],
};
