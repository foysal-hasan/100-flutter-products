import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/session.dart';
import '../../domain/word.dart';
import '../cubits/study_recorder.dart';
import '../start_session.dart';
import '../widgets/mascot.dart';
import '../widgets/mistake_list.dart';
import '../widgets/palette.dart';
import '../widgets/word_tile.dart';
import 'shop_page.dart';

/// Results shown right after a session.
class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key, required this.outcome});

  final SessionOutcome outcome;

  String get _title => switch (outcome.record.kind) {
    SessionKind.lesson => 'Lesson complete!',
    SessionKind.practice => 'Practice complete!',
    SessionKind.checkpoint => 'Checkpoint passed!',
    SessionKind.story => 'Story finished!',
  };

  @override
  Widget build(BuildContext context) {
    final record = outcome.record;
    final words = context.read<CollectionCubit<Word>>();
    final practised = [
      for (final MapEntry(key: id, value: remembered)
          in outcome.practised.entries)
        if (words.byId(id) case final word?) (word, remembered),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          children: [
            const Center(child: Mascot(size: 148, mood: Mood.cheering)),
            const SizedBox(height: 12),
            Text(
              _title,
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              record.title,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(
                    label: outcome.wasBoosted ? 'Double XP' : 'XP',
                    value: '+${record.xp}',
                    icon: Icons.bolt_rounded,
                    color: context.colors.tertiary,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'First try',
                    value: Fmt.percent(record.accuracy),
                    icon: Icons.track_changes_rounded,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Time',
                    value: Fmt.clock(Duration(seconds: record.seconds)),
                    icon: Icons.timer_outlined,
                    color: gemColor,
                  ),
                ),
              ],
            ),
            if (outcome.gems > 0 || outcome.heartEarned) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  if (outcome.gems > 0)
                    Pill(
                      '+${outcome.gems} gems',
                      icon: Icons.diamond_rounded,
                      color: gemColor,
                    ),
                  if (outcome.heartEarned)
                    Pill(
                      '+1 heart',
                      icon: Icons.favorite_rounded,
                      color: context.colors.error,
                    ),
                ],
              ),
            ],
            if (record.mistakes.isNotEmpty) ...[
              const SectionHeader('Worth another look'),
              MistakeList(mistakes: record.mistakes),
            ],
            if (practised.isNotEmpty) ...[
              const SectionHeader('Words practised'),
              Card(
                child: Column(
                  children: [
                    for (final (word, remembered) in practised)
                      WordTile(word: word, remembered: remembered),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: () => context.pop<void>(),
          child: const Text('Continue'),
        ),
      ),
    );
  }
}

/// Shown when hearts run out or a checkpoint is not passed.
class SessionFailedPage extends StatelessWidget {
  const SessionFailedPage({super.key, required this.plan});

  final SessionPlan plan;

  void _retry(BuildContext context) {
    final unit = context.read<CollectionCubit<CourseUnit>>().byId(plan.refId);
    if (unit != null) context.startCheckpoint(unit);
  }

  @override
  Widget build(BuildContext context) {
    final isCheckpoint = plan.kind == SessionKind.checkpoint;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Mascot(size: 140, mood: Mood.sad)),
              const SizedBox(height: 16),
              Text(
                isCheckpoint ? 'Not this time' : 'Out of hearts',
                textAlign: TextAlign.center,
                style: context.text.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                isCheckpoint
                    ? 'More than $checkpointMistakes answers were wrong. The '
                          'lessons of this unit will prepare you.'
                    : 'Hearts return one every 30 minutes. Practising words '
                          'earns one straight away.',
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => isCheckpoint
                    ? _retry(context)
                    : context.push<void>(const ShopPage()),
                child: Text(isCheckpoint ? 'Try again' : 'Refill hearts'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => context.pop<void>(),
                child: const Text('Back to the course'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
