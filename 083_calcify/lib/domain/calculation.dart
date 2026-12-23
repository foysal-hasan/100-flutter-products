import 'package:calcify/core/core.dart';

class Calculation extends Entity {
  const Calculation({
    required this.id,
    required this.expression,
    required this.result,
    required this.createdAt,
    this.note = '',
    this.isPinned = false,
  });

  @override
  final String id;
  final String expression;
  final String result;
  final DateTime createdAt;
  final String note;
  final bool isPinned;

  Calculation copyWith({String? note, bool? isPinned}) => Calculation(
    id: id,
    expression: expression,
    result: result,
    createdAt: createdAt,
    note: note ?? this.note,
    isPinned: isPinned ?? this.isPinned,
  );

  /// Pinned entries never expire. [keepDays] of 0 keeps everything.
  bool isExpired(int keepDays, DateTime now) =>
      keepDays > 0 &&
      !isPinned &&
      createdAt.isBefore(now.subtract(Duration(days: keepDays)));

  @override
  List<Object?> get props => [
    id,
    expression,
    result,
    createdAt,
    note,
    isPinned,
  ];
}

/// Matches expression, result or note; pinned entries first, then newest.
List<Calculation> searchHistory(
  Iterable<Calculation> items, {
  String query = '',
  bool pinnedOnly = false,
}) {
  final q = query.trim().toLowerCase().replaceAll(',', '');
  return items.where((c) {
    if (pinnedOnly && !c.isPinned) return false;
    return q.isEmpty ||
        c.expression.contains(q) ||
        c.result.contains(q) ||
        c.note.toLowerCase().contains(q);
  }).toList()..sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    return b.createdAt.compareTo(a.createdAt);
  });
}

/// A named value usable in any expression.
class Variable extends Entity {
  const Variable({
    required this.id,
    required this.name,
    required this.value,
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final double value;
  final String note;

  @override
  List<Object?> get props => [id, name, value, note];
}

Map<String, double> variableMap(Iterable<Variable> variables) => {
  for (final v in variables) v.name: v.value,
};
