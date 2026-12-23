import 'package:chatterbox/core/core.dart';

class PollOption extends Equatable {
  const PollOption(this.label, [this.voters = const []]);

  final String label;
  final List<String> voters;

  @override
  List<Object?> get props => [label, voters];
}

class Poll extends Equatable {
  const Poll({
    required this.question,
    required this.options,
    this.allowsMultiple = false,
    this.isClosed = false,
  });

  static const maxOptions = 6;

  final String question;
  final List<PollOption> options;
  final bool allowsMultiple;
  final bool isClosed;

  Set<String> get voters => {for (final option in options) ...option.voters};

  /// Share of voters who picked option [index], from 0 to 1.
  double share(int index) {
    final total = voters.length;
    return total == 0 ? 0 : options[index].voters.length / total;
  }

  /// Toggles a vote. Single-choice polls move the vote; closed polls ignore it.
  Poll vote(String userId, int index) {
    if (isClosed || index < 0 || index >= options.length) return this;
    final had = options[index].voters.contains(userId);
    return _with(
      options: [
        for (final (i, option) in options.indexed)
          PollOption(option.label, [
            for (final voter in option.voters)
              if (voter != userId || (i != index && allowsMultiple)) voter,
            if (i == index && !had) userId,
          ]),
      ],
    );
  }

  Poll close() => _with(isClosed: true);

  Poll _with({List<PollOption>? options, bool? isClosed}) => Poll(
    question: question,
    options: options ?? this.options,
    allowsMultiple: allowsMultiple,
    isClosed: isClosed ?? this.isClosed,
  );

  @override
  List<Object?> get props => [question, options, allowsMultiple, isClosed];
}

/// Explains why a poll cannot be posted, or null when it can.
String? validatePoll(String question, List<String> options) {
  if (question.trim().isEmpty) return 'Ask a question';
  final filled = options.map((o) => o.trim()).where((o) => o.isNotEmpty);
  if (filled.length < 2) return 'Add at least two options';
  if (filled.map((o) => o.toLowerCase()).toSet().length != filled.length) {
    return 'Two options are the same';
  }
  return null;
}
