import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import 'activity_page.dart';
import 'check_in_page.dart';
import 'day_page.dart';

class EntryPage extends StatelessWidget {
  const EntryPage({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context) {
    final entry = context.entries.where((e) => e.id == entryId).firstOrNull;
    if (entry == null) return const Scaffold();
    final color = context.moodColor(entry.mood);
    final activities = [
      for (final id in entry.activities) ?context.activity(id),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.alphaBlend(
          color.withValues(alpha: 0.2),
          context.colors.surface,
        ),
        actions: [
          IconButton(
            tooltip: entry.isFavorite ? 'Remove star' : 'Star this entry',
            onPressed: () => context.read<CollectionCubit<MoodEntry>>().update(
              entry.withFavorite(isFavorite: !entry.isFavorite),
            ),
            icon: Icon(
              entry.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Edit entry',
            onPressed: () =>
                context.push<void>(CheckInPage(at: entry.at, entry: entry)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete entry',
            onPressed: () => context
              ..removeWithUndo<MoodEntry>(entry, 'Entry deleted')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                color.withValues(alpha: 0.2),
                context.colors.surface,
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(36),
              ),
            ),
            child: Column(
              children: [
                MoodFace(entry.mood, size: 116),
                const SizedBox(height: 16),
                Text(entry.mood.label, style: context.text.headlineLarge),
                TextButton(
                  onPressed: () => context.push<void>(DayPage(day: entry.day)),
                  child: Text(
                    '${Fmt.pattern('EEEE, d MMMM y', entry.at)} at ${Fmt.time(entry.at)}',
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.note.isNotEmpty)
                  Text(
                    entry.note,
                    style: context.text.titleLarge?.copyWith(
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                if (entry.emotions.isNotEmpty) ...[
                  const SectionHeader('Words'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final word in entry.emotions) Pill(word)],
                  ),
                ],
                if (entry.energy != null || entry.sleepHours != null) ...[
                  const SizedBox(height: 22),
                  AppCard(
                    child: MetricGrid(
                      columns: 2,
                      metrics: [
                        Metric(
                          label: 'Energy',
                          value: entry.energy == null
                              ? '--'
                              : '${entry.energy} of 5',
                        ),
                        Metric(
                          label: 'Sleep before',
                          value: entry.sleepHours == null
                              ? '--'
                              : '${entry.sleepHours!.toStringAsFixed(1)} h',
                        ),
                      ],
                    ),
                  ),
                ],
                if (activities.isNotEmpty) ...[
                  const SectionHeader('Activities'),
                  for (final activity in activities)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InfoRow(
                        leading: TintedIcon(
                          activityIcon(activity),
                          color: context.colors.tertiary,
                        ),
                        title: activity.name,
                        subtitle: 'See how it relates to your mood',
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push<void>(
                          ActivityPage(activityId: activity.id),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
