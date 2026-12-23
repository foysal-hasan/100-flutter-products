import 'package:helpdesk/core/core.dart';

/// Things only some roles may do.
enum Permission {
  assignOthers,
  bulkEdit,
  mergeTickets,
  manageMacros,
  publishArticles,
  editSla,
  manageTeam,
  deleteTickets,
}

enum Role {
  agent('Agent', 'Works tickets and drafts articles', {}),
  lead('Team lead', 'Also assigns, merges and manages macros', {
    Permission.assignOthers,
    Permission.bulkEdit,
    Permission.mergeTickets,
    Permission.manageMacros,
    Permission.publishArticles,
  }),
  admin('Admin', 'Also edits SLA targets, the team and deletes', {
    ...Permission.values,
  });

  const Role(this.label, this.summary, this._permissions);

  final String label;
  final String summary;
  final Set<Permission> _permissions;

  bool can(Permission permission) => _permissions.contains(permission);
}

/// Subject area of a ticket and the team that owns it.
enum Topic {
  technical('Technical', Icons.build_outlined),
  billing('Billing', Icons.receipt_long_outlined),
  account('Account', Icons.manage_accounts_outlined),
  feedback('Feedback', Icons.lightbulb_outline_rounded);

  const Topic(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Record id of the signed-in agent.
const meId = 'a1';

class Agent extends Entity {
  const Agent({
    required this.id,
    required this.name,
    required this.team,
    this.online = true,
    this.capacity = 8,
  });

  @override
  final String id;
  final String name;
  final Topic team;
  final bool online;

  /// Active tickets this agent can hold before auto-assign skips them.
  final int capacity;

  Agent copyWith({Topic? team, bool? online, int? capacity}) => Agent(
    id: id,
    name: name,
    team: team ?? this.team,
    online: online ?? this.online,
    capacity: capacity ?? this.capacity,
  );

  @override
  List<Object?> get props => [id, name, team, online, capacity];
}

enum Plan {
  starter('Starter', Color(0xFF64748B)),
  growth('Growth', Color(0xFF0D9488)),
  enterprise('Enterprise', Color(0xFF7C3AED));

  const Plan(this.label, this.color);

  final String label;
  final Color color;
}

class Customer extends Entity {
  const Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.company,
    required this.plan,
    required this.since,
    this.phone = '',
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final String email;
  final String company;
  final Plan plan;
  final DateTime since;
  final String phone;

  /// Context for agents, never shown to the customer.
  final String note;

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    company,
    plan,
    since,
    phone,
    note,
  ];
}
