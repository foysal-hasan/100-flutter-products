import 'package:moodlight/core/core.dart';

import '../../domain/moments.dart';
import '../../domain/mood_entry.dart';
import '../../domain/mood_stats.dart';
import '../widgets/entry_card.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import '../widgets/today_cards.dart';
import 'check_in_page.dart';
import 'moments_page.dart';
import 'mood_settings_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final unread = unreadMoments(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.pattern('EEEE, d MMMM', DateTime.now())),
        actions: [
          IconButton(
            tooltip: 'Moments',
            onPressed: () => context.push<void>(const MomentsPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const MoodSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<MoodEntry>(
        builder: (context, entries) {
          final now = DateTime.now();
          final today = entriesOn(now, entries);
          final memory = memoryFor(entries, now);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _Glow(today: today),
              const SizedBox(height: 14),
              WeekFaces(entries: entries),
              if (hasHardStretch(entries, now)) ...[
                const SizedBox(height: 14),
                const SupportNudge(),
              ],
              if (today.isNotEmpty) ...[
                const SectionHeader('Today'),
                for (final entry in today)
                  EntryCard(entry: entry, showsDate: false),
              ],
              if (context.prefs.showsPrompt) ...[
                const SizedBox(height: 14),
                const PromptCard(),
              ],
              const GoalsSection(),
              if (memory != null) ...[
                const SectionHeader('Worth remembering'),
                EntryCard(entry: memory),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Glowing card that asks for a mood, or shows the average of the day.
class _Glow extends StatelessWidget {
  const _Glow({required this.today});

  final List<MoodEntry> today;

  @override
  Widget build(BuildContext context) {
    final average = averageMood(today);
    final mood = average == null ? null : Mood.ofScore(average);
    final tone = mood == null
        ? context.colors.primary
        : context.moodColor(mood);
    final name = context.select(
      (AccountCubit c) => c.state.user?.name.split(' ').first,
    );
    void checkIn([Mood? mood]) => context.push<void>(
      CheckInPage(at: DateTime.now(), mood: mood ?? Mood.okay),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: RadialGradient(
          radius: 1.1,
          colors: [tone.withValues(alpha: 0.42), tone.withValues(alpha: 0.08)],
        ),
      ),
      child: Column(
        children: [
          if (mood == null) ...[
            Text(
              name == null
                  ? 'How are you feeling?'
                  : 'How are you feeling, $name?',
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: 22),
            MoodPicker(selected: null, onSelected: checkIn),
          ] else ...[
            MoodFace(mood, size: 112),
            const SizedBox(height: 16),
            Text(
              'Feeling ${mood.label.toLowerCase()}',
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              today.length == 1
                  ? 'Checked in at ${Fmt.time(today.first.at)}'
                  : 'Average of ${today.length} check-ins',
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: checkIn,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Check in again'),
            ),
          ],
        ],
      ),
    );
  }
}
