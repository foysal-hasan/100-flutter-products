import 'package:moodlight/core/core.dart';

import '../../domain/entry_query.dart';
import '../../domain/mood_entry.dart';
import '../../domain/mood_stats.dart';
import '../widgets/entry_card.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import '../widgets/today_cards.dart';
import 'activity_sheet.dart';
import 'calendar_page.dart';
import 'goals_page.dart';

/// Mood with and without one activity, its goal and its entries.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context) {
    final activity = context.activity(activityId);
    if (activity == null) return const Scaffold();
    final all = context.entries;
    final entries = EntryQuery(activityId: activityId).apply(all);
    final effect = activityEffects(
      all,
    ).where((e) => e.activityId == activityId).firstOrNull;
    final goal = context.goals
        .where((g) => g.activityId == activityId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit activity',
            onPressed: () =>
                context.sheet<void>((_) => ActivitySheet(activity: activity)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            children: [
              TintedIcon(
                activityIcon(activity),
                color: context.colors.tertiary,
                size: 68,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.name, style: context.text.headlineMedium),
                    Text(
                      '${activity.group.label}, ${entries.length} check-ins',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (effect == null)
            const AppCard(
              child: Text(
                'A comparison appears after three days with it and three without.',
              ),
            )
          else
            _Comparison(effect: effect),
          const SectionHeader('Weekly goal'),
          if (goal == null)
            OutlinedButton.icon(
              onPressed: () => context.sheet<void>(
                (_) => GoalSheet(activityId: activity.id),
              ),
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Set a goal'),
            )
          else
            GoalRow(
              goal: goal,
              onTap: () => context.sheet<void>((_) => GoalSheet(goal: goal)),
            ),
          if (entries.isNotEmpty) ...[
            const SectionHeader('How those times felt'),
            AppCard(child: MoodBar(entries: entries)),
            const SectionHeader('Latest'),
            for (final entry in entries.take(6)) EntryCard(entry: entry),
          ],
        ],
      ),
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.effect});

  final ActivityEffect effect;

  @override
  Widget build(BuildContext context) {
    final difference = effect.effect;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              for (final (label, mood) in [
                ('With it', effect.withIt),
                ('Without', effect.withoutIt),
              ])
                Expanded(
                  child: Column(
                    children: [
                      MoodFace(Mood.ofScore(mood), size: 58),
                      const SizedBox(height: 10),
                      Text(
                        mood.toStringAsFixed(1),
                        style: context.text.headlineSmall,
                      ),
                      Text(label, style: context.text.bodyMedium),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            difference.abs() < 0.15
                ? 'Your mood is about the same either way.'
                : 'Days with it average ${difference.abs().toStringAsFixed(1)} ${difference > 0 ? 'higher' : 'lower'}.',
            textAlign: TextAlign.center,
            style: context.text.titleSmall,
          ),
        ],
      ),
    );
  }
}
