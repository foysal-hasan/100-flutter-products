import 'package:lingoleap/core/core.dart';

import '../../domain/word.dart';
import '../pages/word_page.dart';
import 'palette.dart';

/// Five bars filled up to the memory stage.
class StrengthBars extends StatelessWidget {
  const StrengthBars({super.key, required this.memory});

  final WordMemory memory;

  @override
  Widget build(BuildContext context) {
    final color = strengthColor(context, memory.strength);
    return Semantics(
      label: memory.strength.label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 3,
        children: [
          for (var i = 1; i <= WordMemory.maxStage; i++)
            Container(
              width: 4,
              height: 5.0 + i * 3,
              decoration: BoxDecoration(
                color: i <= memory.stage
                    ? color
                    : context.colors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class WordTile extends StatelessWidget {
  const WordTile({super.key, required this.word, this.memory, this.remembered});

  final Word word;
  final WordMemory? memory;

  /// Shows a result mark instead of strength on session pages.
  final bool? remembered;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => context.push<void>(WordPage(wordId: word.id)),
    title: Text.rich(
      TextSpan(
        children: [
          if (word.isNoun)
            TextSpan(
              text: '${word.article} ',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
          TextSpan(text: word.spanish),
        ],
      ),
      style: context.text.titleMedium,
    ),
    subtitle: Text(word.english),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (memory?.starred ?? false)
          Icon(Icons.star_rounded, size: 20, color: context.colors.tertiary),
        if (remembered != null)
          Icon(
            remembered! ? Icons.check_circle_rounded : Icons.replay_rounded,
            color: remembered! ? context.colors.primary : context.colors.error,
          )
        else if (memory != null)
          StrengthBars(memory: memory!),
      ],
    ),
  );
}
