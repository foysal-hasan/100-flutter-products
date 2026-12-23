import 'package:lingoleap/core/core.dart';

import '../../domain/session.dart';
import '../pages/word_page.dart';

/// Wrong answers next to the right ones. Tapping opens the word.
class MistakeList extends StatelessWidget {
  const MistakeList({super.key, required this.mistakes});

  final List<Mistake> mistakes;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, mistake) in mistakes.indexed) ...[
          if (i > 0) const Divider(indent: 16, endIndent: 16),
          ListTile(
            onTap: mistake.wordId.isEmpty
                ? null
                : () => context.push<void>(WordPage(wordId: mistake.wordId)),
            title: Text(
              mistake.prompt,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            subtitle: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${mistake.response}  ',
                    style: TextStyle(
                      color: context.colors.error,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  TextSpan(
                    text: mistake.answer,
                    style: TextStyle(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              style: context.text.bodyLarge,
            ),
          ),
        ],
      ],
    ),
  );
}
