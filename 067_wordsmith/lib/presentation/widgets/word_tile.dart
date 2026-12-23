import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';
import '../../domain/word.dart';
import '../pages/word_page.dart';
import 'editorial.dart';

class WordTile extends StatelessWidget {
  const WordTile({super.key, required this.word, this.kicker, this.trailing});

  final Word word;

  /// Small line above the term, for example a date.
  final String? kicker;

  /// Replaces the strength mark.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final strength =
        context
            .select((CollectionCubit<Review> c) => c.byId(word.id))
            ?.strength ??
        Strength.fresh;
    return InkWell(
      onTap: () => context.push<void>(WordPage(wordId: word.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.colors.outlineVariant),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kicker != null)
                    Text(
                      kicker!,
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          word.term,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        word.level.label,
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    word.definition,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing ?? StrengthMark(strength),
          ],
        ),
      ),
    );
  }
}
