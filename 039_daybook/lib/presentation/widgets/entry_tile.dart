import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/diary_search.dart';
import '../diary_context.dart';
import '../pages/entry_page.dart';

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, this.query = ''});

  final DiaryEntry entry;

  /// Search text; the preview shows the part that matches it.
  final String query;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      height: 1.5,
      color: context.colors.onSurfaceVariant,
    );
    final journal = context.watchJournal(entry.journalId);
    return InkWell(
      onTap: () => context.push<void>(EntryPage(entryId: entry.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 54,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.date.day}',
                    style: context.text.headlineLarge?.copyWith(
                      height: 1.05,
                      color: context.colors.primary,
                    ),
                  ),
                  Text(
                    Fmt.pattern('EEE', entry.date),
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge?.copyWith(height: 1.2),
                        ),
                      ),
                      if (entry.favourite)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, top: 3),
                          child: Icon(
                            Icons.bookmark_rounded,
                            size: 18,
                            semanticLabel: 'Favourite',
                            color: context.colors.primary,
                          ),
                        ),
                    ],
                  ),
                  if (context.prefs.showPreviews) ...[
                    const SizedBox(height: 5),
                    Text(
                      excerpt(entry, query),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (entry.mood case final mood?) ...[
                        Icon(
                          moodIcons[mood],
                          size: 17,
                          semanticLabel: mood.label,
                          color: moodColors[mood],
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          [
                            ?journal?.name,
                            if (entry.place.isNotEmpty) entry.place,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
