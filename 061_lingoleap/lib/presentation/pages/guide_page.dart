import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/word.dart';
import '../study_context.dart';
import '../widgets/palette.dart';
import '../widgets/word_tile.dart';

/// Grammar notes and vocabulary of one unit.
class GuidePage extends StatelessWidget {
  const GuidePage({super.key, required this.unit});

  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    final color = unitColor(unit.number);
    final lessons = context
        .watchAll<Lesson>()
        .where((l) => l.unitId == unit.id)
        .toList();
    final words = context.watchAll<Word>();
    return Scaffold(
      appBar: AppBar(title: Text('Unit ${unit.number} guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(unit.title, style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            unit.goal,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (final (i, tip) in unit.tips.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TipCard(number: i + 1, tip: tip, color: color),
            ),
          for (final lesson in lessons) ...[
            SectionHeader(lesson.title),
            Card(
              child: Column(
                children: [
                  for (final word in words)
                    if (word.lessonId == lesson.id) WordTile(word: word),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.number,
    required this.tip,
    required this.color,
  });

  final int number;
  final GrammarTip tip;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 10,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: color,
              child: Text(
                '$number',
                style: context.text.labelLarge?.copyWith(color: inkOn(color)),
              ),
            ),
            Expanded(child: Text(tip.title, style: context.text.titleMedium)),
          ],
        ),
        const SizedBox(height: 10),
        Text(tip.body, style: context.text.bodyMedium?.copyWith(height: 1.45)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              for (final (spanish, english) in tip.examples)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Text(spanish, style: context.text.titleSmall),
                      ),
                      Expanded(
                        child: Text(
                          english,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
