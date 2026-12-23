import 'package:quizarena/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/game_record.dart';
import '../../domain/question.dart';
import '../arena_context.dart';
import '../widgets/answer_review.dart';
import '../widgets/arena_rays.dart';
import '../widgets/category_style.dart';
import 'duel_page.dart';

/// A finished game with every answer explained. Also opened from history.
class ResultPage extends StatelessWidget {
  const ResultPage({super.key, required this.recordId, this.isPast = false});

  final String recordId;

  /// Opened from history instead of right after playing.
  final bool isPast;

  String _headline(GameRecord record) => record.isPerfect
      ? 'Flawless'
      : record.mode == GameMode.survival
      ? '${record.correct} survived'
      : record.accuracy >= 0.6
      ? 'Well played'
      : 'Good effort';

  void _again(BuildContext context, GameRecord record, List<Question> missed) {
    Navigator.of(context).pop();
    switch (record.mode) {
      case GameMode.quick:
        context.playQuick(category: record.category);
      case GameMode.survival:
        context.playSurvival();
      default:
        context.playQuestions('Missed questions', missed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = context.watch<CollectionCubit<GameRecord>>().byId(recordId);
    if (record == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.history_rounded,
          title: 'Game not found',
        ),
      );
    }
    final missed = [
      for (final a in record.answers)
        if (!a.isCorrect) ?context.findQuestion(a.questionId),
    ];
    final canRepeat =
        record.mode == GameMode.quick ||
        record.mode == GameMode.survival ||
        missed.isNotEmpty;
    final duel = record.mode == GameMode.duel
        ? context.watch<CollectionCubit<Duel>>().byId(record.refId)
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isPast ? record.label : 'Result'),
        automaticallyImplyLeading: isPast,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ArenaRays(
            color: categoryColor(record.category),
            origin: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    _headline(record),
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    Fmt.number(record.points),
                    style: context.text.displayLarge?.copyWith(
                      color: coinColor,
                    ),
                  ),
                  Text(
                    'points in ${record.label}',
                    style: context.text.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  if (record.xp > 0 || record.coins > 0) ...[
                    const SizedBox(height: 14),
                    Text(
                      '+${record.xp} XP     +${record.coins} coins',
                      style: context.text.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Right',
                  value: '${record.correct}/${record.total}',
                  icon: Icons.check_circle_rounded,
                  color: goodColor,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Best streak',
                  value: '${record.bestStreak}',
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFF97316),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Time',
                  value: Fmt.clock(Duration(seconds: record.seconds)),
                  icon: Icons.timer_rounded,
                ),
              ),
            ],
          ),
          if (duel != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push<void>(DuelPage(duelId: duel.id)),
              child: const Text('See the duel'),
            ),
          ],
          const SectionHeader('Answers'),
          for (final answer in record.answers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnswerReview(answer: answer),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Row(
          spacing: 10,
          children: [
            if (canRepeat)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _again(context, record, missed),
                  child: Text(
                    record.mode == GameMode.quick ||
                            record.mode == GameMode.survival
                        ? 'Play again'
                        : 'Practise missed',
                  ),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop<void>(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
