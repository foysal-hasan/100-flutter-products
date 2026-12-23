import 'package:stockroom/core/core.dart';

/// One immutable line of history. Entries are only ever appended.
class AuditEntry extends Entity {
  const AuditEntry({
    required this.id,
    required this.area,
    required this.actor,
    required this.summary,
    required this.at,
  });

  @override
  final String id;

  /// Part of the business the change belongs to, used for filtering.
  final String area;
  final String actor;
  final String summary;
  final DateTime at;

  @override
  List<Object?> get props => [id, area, actor, summary, at];
}
