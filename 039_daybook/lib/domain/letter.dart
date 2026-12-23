import 'package:daybook/core/core.dart' show DateOnly, Entity;

/// A letter to the future self. Its text stays sealed until [opensOn].
class Letter extends Entity {
  const Letter({
    required this.id,
    required this.title,
    required this.body,
    required this.writtenAt,
    required this.opensOn,
    this.openedAt,
  });

  @override
  final String id;
  final String title;
  final String body;
  final DateTime writtenAt;
  final DateTime opensOn;

  /// First time the letter was read.
  final DateTime? openedAt;

  bool canOpen(DateTime now) => !now.dateOnly.isBefore(opensOn.dateOnly);

  /// Whole days left; zero once it can be opened.
  int daysLeft(DateTime now) =>
      DateTime.utc(opensOn.year, opensOn.month, opensOn.day)
          .difference(DateTime.utc(now.year, now.month, now.day))
          .inDays
          .clamp(0, 99999);

  Letter opened(DateTime now) => Letter(
    id: id,
    title: title,
    body: body,
    writtenAt: writtenAt,
    opensOn: opensOn,
    openedAt: openedAt ?? now,
  );

  @override
  List<Object?> get props => [id, title, body, writtenAt, opensOn, openedAt];
}

/// Letters that can be opened and have not been read yet.
List<Letter> waitingLetters(Iterable<Letter> letters, DateTime now) =>
    letters.where((l) => l.canOpen(now) && l.openedAt == null).toList();
