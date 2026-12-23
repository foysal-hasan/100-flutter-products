import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/planner.dart';
import '../../domain/session.dart';
import '../../domain/story.dart';
import '../../domain/word.dart';
import '../start_session.dart';
import '../study_context.dart';
import '../widgets/counters.dart';
import '../widgets/mascot.dart';
import '../widgets/palette.dart';
import 'story_page.dart';

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final planner = StudyPlanner(
      words: context.watchAll<Word>(),
      memories: context.watchAll<WordMemory>(),
      log: context.watchAll<SessionRecord>(),
    );
    int count(PracticeFocus focus) => planner.focusWords(focus, now).length;
    final due = count(PracticeFocus.due);
    final path = context.watchPath;
    final units = context.watchAll<CourseUnit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Practise'),
        actions: const [InboxButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _DueCard(due: due),
          const SectionHeader('Targeted practice'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: _FocusCard(
                  focus: PracticeFocus.weak,
                  label: 'Weak words',
                  count: count(PracticeFocus.weak),
                  icon: Icons.battery_2_bar_rounded,
                  color: context.colors.tertiary,
                ),
              ),
              Expanded(
                child: _FocusCard(
                  focus: PracticeFocus.mistakes,
                  label: 'Mistakes',
                  count: count(PracticeFocus.mistakes),
                  icon: Icons.replay_rounded,
                  color: context.colors.error,
                ),
              ),
              Expanded(
                child: _FocusCard(
                  focus: PracticeFocus.starred,
                  label: 'Starred',
                  count: count(PracticeFocus.starred),
                  icon: Icons.star_rounded,
                  color: gemColor,
                ),
              ),
            ],
          ),
          const SectionHeader('Stories'),
          for (final story in context.watchAll<Story>())
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _StoryCard(
                story: story,
                unit: units.where((u) => u.id == story.unitId).firstOrNull,
                isOpen: path.isUnitOpen(story.unitId),
                isRead:
                    context.watchLearner?.stories.contains(story.id) ?? false,
              ),
            ),
        ],
      ),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.due});

  final int due;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            Mascot(size: 76, mood: due == 0 ? Mood.happy : Mood.thinking),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    due == 0
                        ? 'All caught up'
                        : '$due ${due == 1 ? 'word' : 'words'} to review',
                    style: context.text.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    due == 0
                        ? 'New reviews appear as memories fade.'
                        : 'Review now, just before you forget. It also '
                              'restores a heart.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: due == 0
              ? null
              : () => context.startPractice(PracticeFocus.due),
          child: const Text('Start review'),
        ),
      ],
    ),
  );
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({
    required this.focus,
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final PracticeFocus focus;
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: count == 0
        ? () => context.toast('No words in this list right now.')
        : () => context.startPractice(focus),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 14),
        Text('$count', style: context.text.titleLarge),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: context.text.bodyMedium),
        ),
      ],
    ),
  );
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.unit,
    required this.isOpen,
    required this.isRead,
  });

  final Story story;
  final CourseUnit? unit;
  final bool isOpen;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final number = unit?.number ?? 1;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => isOpen
          ? context.push<void>(StoryPage(story: story))
          : context.toast('Reach unit $number to unlock this story.'),
      child: Row(
        spacing: 14,
        children: [
          SizedBox.square(
            dimension: 64,
            child: ArtTile(
              color: isOpen
                  ? unitColor(number)
                  : context.colors.onSurfaceVariant,
              icon: isOpen ? courseIcon(story.icon) : Icons.lock_rounded,
              seed: number,
              radius: 16,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(story.title, style: context.text.titleMedium),
                Text(
                  story.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isRead ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
            color: isRead ? context.colors.primary : null,
          ),
        ],
      ),
    );
  }
}
