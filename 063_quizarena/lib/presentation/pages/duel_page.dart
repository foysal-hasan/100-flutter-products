import 'package:quizarena/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../arena_context.dart';
import '../widgets/answer_review.dart';
import '../widgets/arena_rays.dart';
import '../widgets/category_style.dart';
import '../widgets/duel_tile.dart';
import 'new_duel_page.dart';
import 'rival_page.dart';

/// Both sides of a duel, question by question.
class DuelPage extends StatelessWidget {
  const DuelPage({super.key, required this.duelId});

  final String duelId;

  String _message(Duel duel, DuelStatus status, String name, DateTime now) =>
      switch (status) {
        DuelStatus.yourTurn when duel.hasReplied(now) =>
          '$name has played. Now it is your turn.',
        DuelStatus.yourTurn => 'Play first, then $name answers.',
        DuelStatus.waiting => '$name is still playing. Check back soon.',
        DuelStatus.won => 'You won by ${duel.myTotal - duel.theirTotal}.',
        DuelStatus.lost => '$name won by ${duel.theirTotal - duel.myTotal}.',
        DuelStatus.draw => 'Nobody can be separated here.',
        DuelStatus.expired => 'Time ran out before you played.',
      };

  @override
  Widget build(BuildContext context) {
    final duel = context.watch<CollectionCubit<Duel>>().byId(duelId);
    final rival = duel == null
        ? null
        : context.watch<CollectionCubit<Rival>>().byId(duel.opponentId);
    if (duel == null || rival == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.sports_mma_rounded,
          title: 'This duel no longer exists',
        ),
      );
    }
    final now = DateTime.now();
    final status = duel.statusAt(now);
    final first = rival.name.split(' ').first;
    return Scaffold(
      appBar: AppBar(title: Text('${duel.category?.label ?? 'Mixed'} duel')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ArenaRays(
            color: categoryColor(duel.category),
            origin: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Side(
                        name: context.userName,
                        caption: 'You',
                        points: duel.myPoints.isEmpty ? null : duel.myTotal,
                      ),
                    ),
                    Text(
                      'VS',
                      style: context.text.headlineMedium?.copyWith(
                        color: coinColor,
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            context.push<void>(RivalPage(rivalId: rival.id)),
                        child: _Side(
                          name: rival.name,
                          caption: first,
                          points: status.isFinished ? duel.theirTotal : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  _message(duel, status, first, now),
                  textAlign: TextAlign.center,
                  style: context.text.titleSmall?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (status == DuelStatus.yourTurn)
            _Rules(left: duel.expiresAt.difference(now))
          else ...[
            const SectionHeader('Questions'),
            for (final (i, id) in duel.questionIds.indexed)
              if (context.findQuestion(id) case final question?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: QuestionCard(
                    question: question,
                    isCorrect: i < duel.myPoints.length && duel.myPoints[i] > 0,
                    note: status.isFinished
                        ? 'You ${duel.myPoints.elementAtOrNull(i) ?? 0}, '
                              '$first ${duel.theirPoints[i]}'
                        : 'You ${duel.myPoints[i]}',
                  ),
                ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: switch (status) {
          DuelStatus.yourTurn => FilledButton(
            onPressed: () {
              context
                ..pop<void>()
                ..playDuel(duel);
            },
            child: const Text('Start duel'),
          ),
          DuelStatus.waiting => OutlinedButton(
            onPressed: () => context.pop<void>(),
            child: const Text('Back'),
          ),
          _ => FilledButton(
            onPressed: () => context.push<void>(
              NewDuelPage(rival: rival, category: duel.category),
            ),
            child: const Text('Rematch'),
          ),
        },
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.name,
    required this.caption,
    required this.points,
  });

  final String name;
  final String caption;

  /// Hidden while null.
  final int? points;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      Avatar(name, size: 72),
      Text(
        caption,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleSmall?.copyWith(color: Colors.white),
      ),
      Text(
        points == null ? '?' : '$points',
        style: context.text.headlineMedium?.copyWith(color: Colors.white),
      ),
    ],
  );
}

class _Rules extends StatelessWidget {
  const _Rules({required this.left});

  final Duration left;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 14,
      children: [
        for (final (icon, text) in [
          (Icons.quiz_rounded, 'Five questions, the same for both players'),
          (Icons.timer_rounded, '20 seconds each, faster answers score more'),
          (Icons.block_rounded, 'No lifelines and only one attempt'),
          (Icons.hourglass_bottom_rounded, timeLeft(left)),
        ])
          Row(
            spacing: 12,
            children: [
              Icon(icon, color: context.colors.primary),
              Expanded(child: Text(text, style: context.text.bodyLarge)),
            ],
          ),
      ],
    ),
  );
}
