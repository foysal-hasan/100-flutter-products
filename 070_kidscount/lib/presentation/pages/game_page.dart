import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/session.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import '../widgets/pairs_board.dart';
import '../widgets/question_board.dart';
import '../widgets/tracing_board.dart';
import 'break_page.dart';
import 'result_page.dart';

/// Plays [level] and stores the result. Free practice does not count for the
/// map.
class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.level, this.isPractice = false});

  final Level level;
  final bool isPractice;

  /// Opens the game, or the break screen when today's time is used up.
  static void open(
    BuildContext context,
    Level level, {
    bool isPractice = false,
  }) => context.push<void>(
    context.readFamily().isBreakTime
        ? const BreakPage()
        : GamePage(level: level, isPractice: isPractice),
  );

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _random = Random();
  final _started = DateTime.now();

  void _finish(int correct, int total, List<String> mistakes) {
    final family = context.readFamily();
    final player = family.player;
    if (player == null) {
      Navigator.of(context).pop();
      return;
    }
    final now = DateTime.now();
    final session = Session(
      id: newId(),
      playerId: player.id,
      levelId: widget.isPractice ? null : widget.level.id,
      skill: widget.level.skill,
      correct: correct,
      total: total,
      // A tablet left lying around should not use up the day.
      seconds: now.difference(_started).inSeconds.clamp(1, 600),
      playedAt: now,
      mistakes: mistakes,
    );
    context.read<CollectionCubit<Session>>().add(session);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultPage(
          session: session,
          level: widget.level,
          isPractice: widget.isPractice,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => switch (widget.level.skill) {
    Skill.tracing => TracingBoard(level: widget.level, onFinished: _finish),
    Skill.pairs => PairsBoard(
      level: widget.level,
      random: _random,
      onFinished: _finish,
    ),
    _ => QuestionBoard(
      level: widget.level,
      random: _random,
      onFinished: _finish,
    ),
  };
}
