import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../diary_context.dart';

/// An open notebook with a dated page.
class NotebookArtwork extends StatelessWidget {
  const NotebookArtwork({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: EdgeInsets.fromLTRB(compact ? 40 : 28, 26, compact ? 40 : 28, 0),
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Thursday',
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(moodIcons[Mood.great], color: moodColors[Mood.great]),
              ],
            ),
            Text(
              'Rain on the skylight',
              style: compact
                  ? context.text.titleLarge
                  : context.text.headlineSmall,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < 9; i++)
              Container(
                height: 34,
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.colors.outlineVariant),
                  ),
                ),
                child: i < _lines.length
                    ? Text(
                        _lines[i],
                        maxLines: 1,
                        style: context.text.bodyLarge,
                      )
                    : null,
              ),
          ],
        ),
      ),
    ),
  );

  static const _lines = [
    'Woke before the alarm and',
    'listened. Made coffee slowly.',
    'The morning felt borrowed.',
  ];
}

/// A block of days coloured by mood.
class MoodYearArtwork extends StatelessWidget {
  const MoodYearArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.colors.outlineVariant),
    ),
    child: Center(
      child: AspectRatio(
        aspectRatio: 0.9,
        child: GridView.count(
          crossAxisCount: 9,
          mainAxisSpacing: 5,
          crossAxisSpacing: 5,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < 90; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: i % 7 == 3
                      ? context.colors.outlineVariant
                      : moodColors[Mood.values[_wave(i)]],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  static int _wave(int i) =>
      const [3, 4, 4, 2, 3, 1, 2, 3, 4, 3, 0, 2][i * 5 % 12];
}
