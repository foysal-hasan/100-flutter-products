import 'package:tickerly/core/core.dart';

import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import '../widgets/stock_row.dart';

class StoryPage extends StatelessWidget {
  const StoryPage({super.key, required this.story});

  final NewsStory story;

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    return Scaffold(
      appBar: AppBar(title: Text(story.source)),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(story.title, style: context.text.headlineMedium),
                const SizedBox(height: Gap.sm),
                Caption(
                  '${Fmt.date(story.date)}, ${Fmt.time(story.date)} · '
                  '${story.readingMinutes} min read',
                ),
                const SizedBox(height: Gap.xl),
                for (final paragraph in story.body.split('\n\n'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.lg),
                    child: Text(
                      paragraph,
                      style: context.text.bodyLarge?.copyWith(height: 1.55),
                    ),
                  ),
                const SectionHeader('In this story'),
              ],
            ),
          ),
          for (final symbol in story.symbols)
            if (market[symbol] case final stock?) StockRow(stock),
        ],
      ),
    );
  }
}
