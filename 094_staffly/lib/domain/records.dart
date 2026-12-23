import 'package:staffly/core/core.dart';

/// News for the whole company.
class Announcement extends Entity {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    required this.at,
    this.isPinned = false,
    this.readBy = const {},
  });

  @override
  final String id;
  final String title;
  final String body;
  final String author;
  final DateTime at;
  final bool isPinned;

  /// Employee ids that confirmed reading.
  final Set<String> readBy;

  Announcement readByEmployee(String employeeId) => Announcement(
    id: id,
    title: title,
    body: body,
    author: author,
    at: at,
    isPinned: isPinned,
    readBy: {...readBy, employeeId},
  );

  @override
  List<Object?> get props => [id, title, body, author, at, isPinned, readBy];
}

/// Pinned first, then newest first.
List<Announcement> sortedNews(Iterable<Announcement> items) => [...items]
  ..sort(
    (a, b) =>
        a.isPinned != b.isPinned ? (a.isPinned ? -1 : 1) : b.at.compareTo(a.at),
  );

/// Contract, certificate or permit of one employee.
class EmployeeDocument extends Entity {
  const EmployeeDocument({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.added,
    this.expires,
  });

  @override
  final String id;
  final String employeeId;
  final String name;
  final DateTime added;
  final DateTime? expires;

  /// Days until expiry, negative when it passed, null without expiry.
  int? daysLeft(DateTime now) =>
      expires?.dateOnly.difference(now.dateOnly).inDays;

  bool needsRenewal(DateTime now, {int within = 30}) =>
      (daysLeft(now) ?? within + 1) <= within;

  @override
  List<Object?> get props => [id, employeeId, name, added, expires];
}
