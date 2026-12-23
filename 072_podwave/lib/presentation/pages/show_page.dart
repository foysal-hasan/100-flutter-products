import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/podcast.dart';
import '../listener_context.dart';
import '../widgets/cover_art.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';
import 'show_settings_page.dart';

enum _Filter { all, unplayed, starred }

class ShowPage extends StatefulWidget {
  const ShowPage({super.key, required this.showId});

  final String showId;

  @override
  State<ShowPage> createState() => _ShowPageState();
}

class _ShowPageState extends State<ShowPage> {
  _Filter _filter = _Filter.all;
  EpisodeSort _sort = EpisodeSort.newest;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final show = context.watch<CollectionCubit<Show>>().byId(widget.showId);
    if (show == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.podcasts_rounded,
          title: 'Show unavailable',
        ),
      );
    }
    final library = context.library;
    final own = library.episodes.where((e) => e.showId == show.id).toList();
    final shown = _sort.apply(
      own.where((e) {
        final state = library.stateOf(e.id);
        return e.matches(_query) &&
            switch (_filter) {
              _Filter.all => true,
              _Filter.unplayed => !state.isPlayed,
              _Filter.starred => state.isStarred,
            };
      }),
    );
    final played = own.where((e) => library.stateOf(e.id).isPlayed).length;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Show settings',
            onPressed: () =>
                context.push<void>(ShowSettingsPage(showId: show.id)),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          _Header(show),
          const SizedBox(height: Gap.lg),
          Text(show.about, style: context.text.bodyLarge),
          const SizedBox(height: Gap.sm),
          Text(
            '${show.schedule} · ${Fmt.compact(show.followers)} followers · '
            '$played of ${own.length} played',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SectionHeader(
            'Episodes',
            actionLabel: _sort.label,
            onAction: () => setState(
              () => _sort = EpisodeSort
                  .values[(_sort.index + 1) % EpisodeSort.values.length],
            ),
          ),
          SearchField(
            hint: 'Search this show',
            onChanged: (q) => setState(() => _query = q),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<_Filter>(
            values: _Filter.values,
            selected: _filter,
            labelOf: (f) => switch (f) {
              _Filter.all => 'All',
              _Filter.unplayed => 'Unplayed',
              _Filter.starred => 'Starred',
            },
            onSelected: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: Gap.sm),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.filter_alt_off_rounded,
              title: 'No episodes here',
              actionLabel: _filter == _Filter.all ? null : 'Clear filters',
              onAction: () => setState(() => _filter = _Filter.all),
            ),
          for (final episode in shown) EpisodeTile(episode, showCover: false),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.show);

  final Show show;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox.square(dimension: 144, child: ShowArt(show, radius: 24)),
      const SizedBox(width: Gap.lg),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Pill(show.topic),
            const SizedBox(height: Gap.sm),
            Text(show.title, style: context.text.headlineSmall),
            Text(
              show.host,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.md),
            SubscribeButton(show),
          ],
        ),
      ),
    ],
  );
}
