import 'package:staffly/core/core.dart';

enum TaskOwner {
  hr('HR'),
  manager('Manager'),
  it('IT'),
  newHire('New hire');

  const TaskOwner(this.label);

  final String label;
}

class OnboardingTask extends Equatable {
  const OnboardingTask({
    required this.title,
    required this.owner,
    required this.day,
    this.doneAt,
    this.doneBy = '',
  });

  final String title;
  final TaskOwner owner;

  /// Due day relative to the start date; negative means before it.
  final int day;
  final DateTime? doneAt;
  final String doneBy;

  bool get isDone => doneAt != null;

  @override
  List<Object?> get props => [title, owner, day, doneAt, doneBy];
}

/// Default checklist of every new hire.
const onboardingTemplate = [
  OnboardingTask(
    title: 'Send the signed contract',
    owner: TaskOwner.hr,
    day: -7,
  ),
  OnboardingTask(
    title: 'Prepare laptop and accounts',
    owner: TaskOwner.it,
    day: -3,
  ),
  OnboardingTask(
    title: 'Welcome tour and team lunch',
    owner: TaskOwner.manager,
    day: 0,
  ),
  OnboardingTask(
    title: 'Add emergency contact and bank details',
    owner: TaskOwner.newHire,
    day: 1,
  ),
  OnboardingTask(
    title: 'Finish the security training',
    owner: TaskOwner.newHire,
    day: 5,
  ),
  OnboardingTask(
    title: 'Agree goals for the first 90 days',
    owner: TaskOwner.manager,
    day: 7,
  ),
  OnboardingTask(
    title: 'First-month conversation',
    owner: TaskOwner.hr,
    day: 30,
  ),
];

class Onboarding extends Entity {
  const Onboarding({
    required this.id,
    required this.employeeId,
    required this.startDate,
    required this.tasks,
  });

  @override
  final String id;
  final String employeeId;
  final DateTime startDate;
  final List<OnboardingTask> tasks;

  int get doneCount => tasks.where((t) => t.isDone).length;
  double get progress => tasks.isEmpty ? 1 : doneCount / tasks.length;
  bool get isComplete => doneCount == tasks.length;

  DateTime dueDate(OnboardingTask task) =>
      DateTime(startDate.year, startDate.month, startDate.day + task.day);

  bool isOverdue(OnboardingTask task, DateTime now) =>
      !task.isDone && dueDate(task).isBefore(now.dateOnly);

  int overdueCount(DateTime now) =>
      tasks.where((t) => isOverdue(t, now)).length;

  Onboarding toggle(int index, {required String by, required DateTime now}) =>
      _with([
        for (final (i, t) in tasks.indexed)
          i != index
              ? t
              : OnboardingTask(
                  title: t.title,
                  owner: t.owner,
                  day: t.day,
                  doneAt: t.isDone ? null : now,
                  doneBy: t.isDone ? '' : by,
                ),
      ]);

  Onboarding add(OnboardingTask task) =>
      _with([...tasks, task]..sort((a, b) => a.day.compareTo(b.day)));

  Onboarding _with(List<OnboardingTask> tasks) => Onboarding(
    id: id,
    employeeId: employeeId,
    startDate: startDate,
    tasks: tasks,
  );

  @override
  List<Object?> get props => [id, employeeId, startDate, tasks];
}
