import 'package:tickerly/core/core.dart';

import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import '../widgets/story_tile.dart';
import 'story_page.dart';

enum _Scope {
  all('Everything'),
  mine('My stocks'),
  watched('Watchlists');

  const _Scope(this.label);

  final String label;
}

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  _Scope _scope = _Scope.all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('News')),
    body: CollectionView<NewsStory>(
      builder: (context, all) {
        final symbols = switch (_scope) {
          _Scope.all => null,
          _Scope.mine => {
            for (final p in context.watchPortfolio().positions) p.symbol,
          },
          _Scope.watched => {
            for (final l in context.watchLists()) ...l.symbols,
          },
        };
        final stories =
            all
                .where(
                  (s) => symbols == null || s.symbols.any(symbols.contains),
                )
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            ChoiceChips<_Scope>(
              values: _Scope.values,
              labelOf: (s) => s.label,
              selected: _scope,
              onSelected: (s) => setState(() => _scope = s),
            ),
            const SizedBox(height: Gap.md),
            if (stories.isEmpty)
              EmptyState(
                icon: Icons.newspaper_rounded,
                title: 'No stories',
                message: 'Nothing was written about these stocks lately.',
                actionLabel: 'Show everything',
                onAction: () => setState(() => _scope = _Scope.all),
              )
            else ...[
              _LeadStory(stories.first),
              for (final s in stories.skip(1)) StoryTile(s),
            ],
          ],
        );
      },
    ),
  );
}

class _LeadStory extends StatelessWidget {
  const _LeadStory(this.story);

  final NewsStory story;

  @override
  Widget build(BuildContext context) {
    final stock = context.watchMarket()[story.symbols.firstOrNull];
    return AppCard(
      onTap: () => context.push<void>(StoryPage(story: story)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stock != null)
            Row(
              children: [
                TickerBadge(stock.id, size: 32),
                const SizedBox(width: Gap.sm),
                Text(stock.id, style: context.text.titleSmall),
                const Spacer(),
                ChangeText(stock.dayChange),
              ],
            ),
          const SizedBox(height: Gap.md),
          Text(story.title, style: context.text.headlineSmall),
          const SizedBox(height: Gap.sm),
          Text(
            story.body.split('\n').first,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Caption('${story.source} · ${Fmt.ago(story.date)}'),
        ],
      ),
    );
  }
}
