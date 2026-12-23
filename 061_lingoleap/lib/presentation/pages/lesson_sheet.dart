import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/word.dart';
import '../start_session.dart';
import '../study_context.dart';
import '../widgets/palette.dart';
import '../widgets/word_tile.dart';

/// Preview of a lesson before starting it.
class LessonSheet extends StatelessWidget {
  const LessonSheet({super.key, required this.lessonId, required this.opener});

  final String lessonId;

  /// Context below the sheet, used to push the session.
  final BuildContext opener;

  void _start(BuildContext context, VoidCallback start) {
    context.pop<void>();
    if (opener.mounted) start();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = context.read<CollectionCubit<Lesson>>().byId(lessonId)!;
    final isDone = context.watchPath.completed.contains(lessonId);
    final words = context
        .watchAll<Word>()
        .where((w) => w.lessonId == lessonId)
        .toList();
    final memories = context.watch<CollectionCubit<WordMemory>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 14,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: context.colors.primary.withValues(alpha: 0.14),
              child: Icon(
                courseIcon(lesson.icon),
                color: context.colors.primary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title, style: context.text.titleLarge),
                  Text(
                    isDone
                        ? 'Completed. Repeating gives half the XP.'
                        : '${words.length} new words, about 4 minutes',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (final word in words)
                WordTile(word: word, memory: memories.byId(word.id)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => _start(context, () => opener.startLesson(lesson)),
          child: Text(isDone ? 'Repeat lesson' : 'Start lesson'),
        ),
        if (isDone) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => _start(
              context,
              () => opener.startWordPractice(lesson.title, [
                for (final w in words) w.id,
              ]),
            ),
            child: const Text('Practise these words'),
          ),
        ],
      ],
    );
  }
}
