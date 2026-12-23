import 'package:metricly/core/core.dart';

import 'metric.dart';
import 'period.dart';

enum Permission { annotate, editReports, editGoals, editAlerts, seeAudit }

enum Role {
  viewer('Viewer', 'Reads dashboards and reports', {}),
  analyst('Analyst', 'Also saves reports, notes and alert rules', {
    Permission.annotate,
    Permission.editReports,
    Permission.editAlerts,
  }),
  admin('Admin', 'Also sets goals and reads the audit trail', {
    ...Permission.values,
  });

  const Role(this.label, this.summary, this._permissions);

  final String label;
  final String summary;
  final Set<Permission> _permissions;

  bool can(Permission permission) => _permissions.contains(permission);
}

/// Who changed what in the workspace.
class AuditEntry extends Entity {
  const AuditEntry({
    required this.id,
    required this.at,
    required this.actor,
    required this.text,
  });

  @override
  final String id;
  final DateTime at;
  final String actor;
  final String text;

  @override
  List<Object?> get props => [id, at, actor, text];
}

/// Spreadsheet-ready values, with the comparison when it has the same length.
String seriesToCsv(
  Metric metric,
  Map<String, List<Point>> lines, {
  List<Point>? before,
}) {
  String cell(String text) => '"${text.replaceAll('"', '""')}"';
  String number(double v) => metric.isMoney
      ? (v / 100).toStringAsFixed(2)
      : metric.isPercent
      ? v.toStringAsFixed(5)
      : v.toStringAsFixed(0);
  final first = lines.values.first;
  final compare = before != null && before.length == first.length;
  return [
    [
      cell('Date'),
      for (final name in lines.keys) cell(name),
      if (compare) cell('Before'),
    ].join(','),
    for (var i = 0; i < first.length; i++)
      [
        Fmt.pattern('yyyy-MM-dd', first[i].date),
        for (final line in lines.values) number(line[i].value),
        if (compare) number(before[i].value),
      ].join(','),
  ].join('\r\n');
}
