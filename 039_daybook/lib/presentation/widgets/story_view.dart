import 'package:daybook/core/core.dart';

import '../../domain/story.dart';
import '../diary_context.dart';

/// Renders an entry's light markup at the user's reading size.
class StoryView extends StatelessWidget {
  const StoryView(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    final body = context.text.bodyLarge!.copyWith(
      fontSize: context.prefs.readingSize.points,
      height: 1.7,
      letterSpacing: 0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in parseStory(source))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: switch (block.style) {
              StoryStyle.paragraph => _Rich(block.spans, body),
              StoryStyle.heading => _Rich(
                block.spans,
                context.text.headlineSmall!,
              ),
              StoryStyle.quote => Container(
                padding: const EdgeInsets.only(left: 16),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: context.colors.primary, width: 3),
                  ),
                ),
                child: _Rich(
                  block.spans,
                  body.copyWith(
                    fontStyle: FontStyle.italic,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              StoryStyle.bullet => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•  ',
                    style: body.copyWith(color: context.colors.primary),
                  ),
                  Expanded(child: _Rich(block.spans, body)),
                ],
              ),
            },
          ),
      ],
    );
  }
}

class _Rich extends StatelessWidget {
  const _Rich(this.spans, this.style);

  final List<StorySpan> spans;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: style,
      children: [
        for (final span in spans)
          TextSpan(
            text: span.text,
            style: TextStyle(
              fontWeight: span.bold ? FontWeight.w700 : null,
              fontStyle: span.italic ? FontStyle.italic : null,
            ),
          ),
      ],
    ),
  );
}
