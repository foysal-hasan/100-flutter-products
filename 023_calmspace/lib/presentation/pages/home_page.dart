import 'package:calmspace/core/core.dart';

import '../../domain/course.dart';
import '../../domain/meditation.dart';
import '../../domain/practice.dart';
import '../../domain/wellbeing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/check_in_sheet.dart';
import '../widgets/course_card.dart';
import '../widgets/mood_style.dart';
import '../widgets/session_card.dart';
import 'letters_page.dart';
import 'mood_page.dart';
import 'preferences_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Mood _mood = Mood.anxious;

  static String _greeting(int hour) => hour < 5
      ? 'Still up'
      : hour < 12
      ? 'Good morning'
      : hour < 18
      ? 'Good afternoon'
      : 'Good evening';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final seen = context.prefs.lettersSeen ?? daysBefore(now, 3);
    final unread = context
        .watchLetters()
        .where((l) => l.date.isAfter(seen))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${_greeting(now.hour)}, ${name.split(' ').first}',
          style: context.text.titleMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'Letters',
            onPressed: () => context.push<void>(const LettersPage()),
            icon: Badge(
              isLabelVisible: unread > 0,
              child: const Icon(Icons.mail_outline_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PreferencesPage()),
            icon: Avatar(name, size: 32, color: context.colors.primary),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Meditation>(
        empty: const EmptyState(
          icon: Icons.spa_outlined,
          title: 'No sessions yet',
        ),
        builder: (context, all) {
          final suggestions = suggest(
            sessions: all,
            sittings: context.watchSittings(),
            mood: _mood,
            now: now,
            preferredMinutes: context.prefs.preferredMinutes,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                'How are you\narriving today?',
                style: context.text.displaySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: Gap.xl),
              Row(
                children: [
                  for (final mood in Mood.values)
                    Expanded(
                      child: _MoodButton(
                        mood: mood,
                        selected: mood == _mood,
                        onTap: () => setState(() => _mood = mood),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              _CheckInLine(feeling: _mood),
              const SizedBox(height: Gap.lg),
              for (final (i, s) in suggestions.take(3).indexed) ...[
                SessionCard(
                  s.session,
                  reason: s.reason,
                  height: i == 0 ? 220 : 128,
                ),
                const SizedBox(height: Gap.md),
              ],
              const _TodayGoal(),
              const _NextLesson(),
            ],
          );
        },
      ),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final Mood mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(32),
    child: Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: selected
              ? context.colors.primary
              : context.colors.surfaceContainerLow,
          child: Icon(
            moodIcon(mood),
            color: selected
                ? context.colors.onPrimary
                : context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.sm),
        FittedBox(child: Text(mood.label, style: context.text.labelMedium)),
      ],
    ),
  );
}

class _CheckInLine extends StatelessWidget {
  const _CheckInLine({required this.feeling});

  final Mood feeling;

  @override
  Widget build(BuildContext context) {
    final today = [
      for (final c in context.watch<CollectionCubit<CheckIn>>().items)
        if (c.date.isSameDay(DateTime.now())) c,
    ]..sort((a, b) => b.date.compareTo(a.date));
    final last = today.firstOrNull;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      onTap: () => last == null
          ? context.sheet<void>((_) => CheckInSheet(feeling: feeling))
          : context.push<void>(const MoodPage()),
      child: Row(
        children: [
          Icon(
            last == null ? Icons.add_reaction_outlined : levelIcon(last.level),
            color: last == null
                ? context.colors.primary
                : levelColor(last.level),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Text(
              last == null
                  ? 'Check in to see what helps you over time'
                  : 'You felt ${last.label.toLowerCase()} at ${Fmt.time(last.date)}',
              style: context.text.titleSmall,
            ),
          ),
          if (last != null)
            IconButton(
              tooltip: 'Check in again',
              onPressed: () =>
                  context.sheet<void>((_) => CheckInSheet(feeling: feeling)),
              icon: const Icon(Icons.add_rounded),
            )
          else
            const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _TodayGoal extends StatelessWidget {
  const _TodayGoal();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sittings = context.watchSittings();
    final goal = context.prefs.goalMinutes;
    final minutes = minutesOn(sittings, now);
    final streak = practiceStreak(sittings, now, grace: context.prefs.grace);
    return AppCard(
      onTap: () => AppShell.goTo(context, 3),
      child: Row(
        children: [
          ProgressRing(
            value: minutes / goal,
            size: 58,
            thickness: 6,
            color: context.colors.tertiary,
            child: Text('$minutes', style: context.text.titleMedium),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  minutes >= goal
                      ? 'Your quiet for today is done'
                      : '${goal - minutes} min left of your $goal',
                  style: context.text.titleMedium,
                ),
                Text(
                  streak == 0
                      ? 'Begin whenever you like'
                      : '$streak ${streak == 1 ? 'day' : 'days'} in a row',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextLesson extends StatelessWidget {
  const _NextLesson();

  @override
  Widget build(BuildContext context) {
    final sittings = context.watchSittings();
    final active = [
      for (final course in context.watch<CollectionCubit<Course>>().items)
        CourseProgress(course, sittings, DateTime.now()),
    ].where((p) => p.started && !p.finished).firstOrNull;
    if (active == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Continue your course'),
        CourseCard(active),
      ],
    );
  }
}
