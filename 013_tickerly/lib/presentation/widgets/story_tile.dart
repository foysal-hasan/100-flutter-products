import 'package:tickerly/core/core.dart';

import '../../domain/watchlist.dart';
import '../pages/story_page.dart';
import 'change_text.dart';

class StoryTile extends StatelessWidget {
  const StoryTile(this.story, {super.key});

  final NewsStory story;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(StoryPage(story: story)),
    child: Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 5),
                Caption('${story.source} · ${Fmt.ago(story.date)}'),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          TickerBadge(story.symbols.firstOrNull ?? '··', size: 44),
        ],
      ),
    ),
  );
}
