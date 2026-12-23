import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../pages/entry_page.dart';
import 'mood_context.dart';
import 'mood_face.dart';

class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry, this.showsDate = true});

  final MoodEntry entry;
  final bool showsDate;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final names = [
      for (final id in entry.activities) ?context.activity(id)?.name,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push<void>(EntryPage(entryId: entry.id)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoodFace(entry.mood),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(entry.mood.label, style: context.text.titleMedium),
                      const Spacer(),
                      if (entry.isFavorite)
                        Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: context.colors.tertiary,
                        ),
                      const SizedBox(width: 4),
                      Text(
                        showsDate
                            ? '${Fmt.weekday(entry.at)}, ${Fmt.time(entry.at)}'
                            : Fmt.time(entry.at),
                        style: muted,
                      ),
                    ],
                  ),
                  if (entry.emotions.isNotEmpty)
                    Text(entry.emotions.join(', '), style: muted),
                  if (entry.note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      entry.note,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyLarge,
                    ),
                  ],
                  if (names.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final name in names)
                          Pill(name, color: context.colors.tertiary),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
