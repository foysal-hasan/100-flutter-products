import 'package:pipeline_crm/core/core.dart';

enum AuditKind {
  deal('Deals', Icons.view_kanban_outlined),
  quote('Quotes', Icons.request_quote_outlined),
  contact('People', Icons.person_outline),
  activity('Activities', Icons.task_alt_outlined),
  team('Team', Icons.shield_outlined);

  const AuditKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// One immutable line of history. Entries are only ever appended.
class AuditEntry extends Entity {
  const AuditEntry({
    required this.id,
    required this.kind,
    required this.actor,
    required this.summary,
    required this.at,
    this.dealId,
  });

  @override
  final String id;
  final AuditKind kind;
  final String actor;
  final String summary;
  final DateTime at;
  final String? dealId;

  @override
  List<Object?> get props => [id, kind, actor, summary, at, dealId];
}

class Note extends Entity {
  const Note({
    required this.id,
    required this.dealId,
    required this.author,
    required this.text,
    required this.at,
  });

  @override
  final String id;
  final String dealId;
  final String author;
  final String text;
  final DateTime at;

  @override
  List<Object?> get props => [id, dealId, author, text, at];
}
