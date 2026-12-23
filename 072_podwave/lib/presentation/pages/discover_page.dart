import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../cubits/preferences_cubit.dart';
import '../listener_context.dart';
import '../widgets/cover_art.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';
import 'show_page.dart';
import 'topic_page.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _searchFor(String text) {
    _controller.text = text;
    setState(() => _query = text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Discover')),
    bottomNavigationBar: const MiniPlayer(),
    body: CollectionView<Show>(
      builder: (context, shows) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Focus(
            onFocusChange: (hasFocus) {
              if (!hasFocus) {
                context.read<PreferencesCubit>().rememberSearch(_query);
              }
            },
            child: SearchField(
              controller: _controller,
              hint: 'Shows, hosts, episodes, chapters',
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          if (_query.trim().isEmpty)
            _Browse(shows: shows, onSearch: _searchFor)
          else
            _Results(shows: shows, query: _query),
        ],
      ),
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({required this.shows, required this.query});

  final List<Show> shows;
  final String query;

  @override
  Widget build(BuildContext context) {
    final showHits = shows.where((s) => s.matches(query)).toList();
    final episodeHits = context
        .all<Episode>()
        .where((e) => e.matches(query))
        .take(20)
        .toList();
    if (showHits.isEmpty && episodeHits.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Nothing found',
        message: 'Try a host, a topic or a word from the show notes.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHits.isNotEmpty) ...[
          SectionHeader('Shows (${showHits.length})'),
          for (final show in showHits) ShowRow(show),
        ],
        if (episodeHits.isNotEmpty) ...[
          SectionHeader('Episodes (${episodeHits.length})'),
          for (final episode in episodeHits) EpisodeTile(episode),
        ],
      ],
    );
  }
}

class _Browse extends StatelessWidget {
  const _Browse({required this.shows, required this.onSearch});

  final List<Show> shows;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final charts = [...shows]
      ..sort((a, b) => b.followers.compareTo(a.followers));
    final fresh = charts.where((s) => !s.isSubscribed).toList();
    final recent = context.prefs.recentSearches;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recent.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Gap.md),
            child: Wrap(
              spacing: Gap.sm,
              children: [
                for (final text in recent)
                  ActionChip(
                    avatar: const Icon(Icons.history_rounded, size: 18),
                    label: Text(text),
                    onPressed: () => onSearch(text),
                  ),
              ],
            ),
          ),
        if (fresh.isNotEmpty) ...[
          const SectionHeader('Worth a first listen'),
          SizedBox(
            height: 208,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: fresh.length,
              separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
              itemBuilder: (_, i) =>
                  SizedBox(width: 156, child: ShowPoster(fresh[i])),
            ),
          ),
        ],
        const SectionHeader('Topics'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final topic in {for (final s in shows) s.topic})
              ActionChip(
                label: Text(topic),
                onPressed: () => context.push<void>(TopicPage(topic: topic)),
              ),
          ],
        ),
        const SectionHeader('Most followed'),
        for (final (i, show) in charts.take(6).indexed)
          ShowRow(show, rank: i + 1),
      ],
    );
  }
}

/// Show in a list, with a follow toggle and an optional chart position.
class ShowRow extends StatelessWidget {
  const ShowRow(this.show, {super.key, this.rank});

  final Show show;
  final int? rank;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => context.push<void>(ShowPage(showId: show.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Row(
        children: [
          if (rank != null)
            SizedBox(
              width: 32,
              child: Text('$rank', style: context.text.titleLarge),
            ),
          SizedBox.square(dimension: 56, child: ShowArt(show, radius: 14)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(show.title, style: context.text.titleSmall),
                Text(
                  '${show.topic} · ${Fmt.compact(show.followers)} followers',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: show.isSubscribed
                ? 'Unfollow ${show.title}'
                : 'Follow ${show.title}',
            onPressed: () => context.store<Show>().update(
              show.copyWith(isSubscribed: !show.isSubscribed),
            ),
            icon: Icon(
              show.isSubscribed
                  ? Icons.check_circle_rounded
                  : Icons.add_circle_outline_rounded,
              color: show.isSubscribed ? context.colors.primary : null,
            ),
          ),
        ],
      ),
    ),
  );
}
