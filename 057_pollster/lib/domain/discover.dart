import 'poll.dart';
import 'tally.dart';

enum PollSort {
  trending('Trending'),
  newest('Newest'),
  endingSoon('Ending soon'),
  mostVotes('Most votes'),
  closest('Closest race');

  const PollSort(this.label);

  final String label;
}

enum PollStatus {
  open('Open'),
  closed('Closed'),
  any('Any');

  const PollStatus(this.label);

  final String label;
}

/// Voters per hour since publishing; the extra hours stop brand-new polls from
/// winning with a handful of votes.
double momentum(Poll poll, DateTime now) =>
    poll.voters / (now.difference(poll.createdAt).inMinutes / 60 + 6);

class PollQuery {
  const PollQuery({
    this.text = '',
    this.category,
    this.type,
    this.status = PollStatus.any,
    this.unvotedOnly = false,
  });

  final String text;
  final PollCategory? category;
  final PollType? type;
  final PollStatus status;
  final bool unvotedOnly;

  int get filterCount => [
    type != null,
    status != PollStatus.any,
    unvotedOnly,
  ].where((on) => on).length;

  PollQuery copyWith({
    String? text,
    PollCategory? Function()? category,
    PollType? Function()? type,
    PollStatus? status,
    bool? unvotedOnly,
  }) => PollQuery(
    text: text ?? this.text,
    category: category == null ? this.category : category(),
    type: type == null ? this.type : type(),
    status: status ?? this.status,
    unvotedOnly: unvotedOnly ?? this.unvotedOnly,
  );

  bool matches(Poll poll, DateTime now) {
    final haystack =
        '${poll.question} ${poll.options.map((o) => o.label).join(' ')}'
            .toLowerCase();
    return text
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .every((word) => haystack.contains(word)) &&
        (category == null || poll.category == category) &&
        (type == null || poll.type == type) &&
        (!unvotedOnly || !poll.hasVoted) &&
        switch (status) {
          PollStatus.any => true,
          PollStatus.open => poll.isOpen(now),
          PollStatus.closed => !poll.isOpen(now),
        };
  }
}

List<Poll> sortPolls(Iterable<Poll> polls, PollSort sort, DateTime now) =>
    polls.toList()..sort((a, b) {
      // Closed polls always follow open ones, except by date and votes.
      final openFirst = (b.isOpen(now) ? 1 : 0) - (a.isOpen(now) ? 1 : 0);
      return switch (sort) {
        PollSort.trending =>
          openFirst != 0
              ? openFirst
              : momentum(b, now).compareTo(momentum(a, now)),
        PollSort.newest => b.createdAt.compareTo(a.createdAt),
        PollSort.endingSoon =>
          openFirst != 0
              ? openFirst
              : a.isOpen(now)
              ? a.endsAt.compareTo(b.endsAt)
              : b.endsAt.compareTo(a.endsAt),
        PollSort.mostVotes => b.voters.compareTo(a.voters),
        PollSort.closest => a.margin.compareTo(b.margin),
      };
    });
