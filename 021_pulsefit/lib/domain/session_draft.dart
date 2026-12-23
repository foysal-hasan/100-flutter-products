import 'package:pulsefit/core/core.dart';

import 'workout.dart';

/// Unfinished workout, kept so that closing the app never loses sets.
class SessionDraft extends Equatable {
  const SessionDraft({
    required this.program,
    required this.sets,
    required this.elapsed,
    required this.savedAt,
  });

  final Program program;
  final List<SetLog> sets;
  final int elapsed;
  final DateTime savedAt;

  @override
  List<Object?> get props => [program, sets, elapsed, savedAt];
}
