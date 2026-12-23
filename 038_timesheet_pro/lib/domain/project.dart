import 'package:timesheet_pro/core/core.dart' show Entity;

class Client extends Entity {
  const Client({
    required this.id,
    required this.name,
    this.contact = '',
    this.email = '',
    this.address = '',
    this.termsDays = 14,
  });

  @override
  final String id;
  final String name;
  final String contact;
  final String email;
  final String address;

  /// Days between issuing an invoice and its due date.
  final int termsDays;

  @override
  List<Object?> get props => [id, name, contact, email, address, termsDays];
}

class Project extends Entity {
  const Project({
    required this.id,
    required this.name,
    required this.clientId,
    required this.rateCents,
    required this.color,
    this.tasks = const [],
    this.budgetHours,
    this.archived = false,
  });

  @override
  final String id;
  final String name;
  final String clientId;

  /// Hourly rate; zero marks a non-billable project.
  final int rateCents;
  final int color;
  final List<String> tasks;

  /// Agreed effort. Null means no limit.
  final int? budgetHours;

  /// Archived projects keep their history but take no new time.
  final bool archived;

  bool get isBillable => rateCents > 0;

  Project copyWith({List<String>? tasks, bool? archived}) => Project(
    id: id,
    name: name,
    clientId: clientId,
    rateCents: rateCents,
    color: color,
    tasks: tasks ?? this.tasks,
    budgetHours: budgetHours,
    archived: archived ?? this.archived,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    clientId,
    rateCents,
    color,
    tasks,
    budgetHours,
    archived,
  ];
}
