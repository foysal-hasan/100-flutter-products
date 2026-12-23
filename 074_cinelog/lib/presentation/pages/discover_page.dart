import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/film_query.dart';
import '../film_context.dart';
import '../widgets/film_filter_sheet.dart';
import '../widgets/film_widgets.dart';
import 'film_page.dart';
import 'upcoming_page.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _controller = TextEditingController();
  FilmQuery _query = const FilmQuery();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _editFilters() async {
    final next = await context.sheet<FilmQuery>((_) => FilmFilterSheet(_query));
    if (next != null && mounted) setState(() => _query = next);
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = FilmQuery(sort: _query.sort));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Films')),
    body: CollectionView<Film>(
      builder: (context, films) {
        final now = DateTime.now();
        final shown = _query.run(
          films,
          diary: context.diary,
          services: context.prefs.services,
          now: now,
        );
        final upcoming = films.where((f) => !f.isReleased(now)).toList()
          ..sort((a, b) => a.releasedOn.compareTo(b.releasedOn));
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _controller,
                        hint: 'Title, director or actor',
                        onChanged: (q) =>
                            setState(() => _query = _query.copyWith(text: q)),
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    IconButton.outlined(
                      tooltip: 'Filters',
                      onPressed: _editFilters,
                      icon: Badge.count(
                        count: _query.filterCount,
                        isLabelVisible: _query.filterCount > 0,
                        child: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ChoiceChips<Genre?>(
                values: const [null, ...Genre.values],
                selected: _query.genre,
                labelOf: (g) => g?.label ?? 'All',
                onSelected: (g) =>
                    setState(() => _query = _query.copyWith(genre: () => g)),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              ),
            ),
            if (_query.isIdle && upcoming.isNotEmpty)
              SliverToBoxAdapter(child: _ComingSoon(upcoming)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  '${shown.length} films',
                  actionLabel: _query.isIdle ? _query.sort.label : 'Clear',
                  onAction: _query.isIdle ? _editFilters : _clear,
                  padding: const EdgeInsets.symmetric(vertical: Gap.sm),
                ),
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.movie_filter_outlined,
                  title: 'No films match',
                  message: 'Try another name or fewer filters.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: posterGrid,
                  itemCount: shown.length,
                  itemBuilder: (_, i) => PosterCard(shown[i]),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon(this.films);

  final List<Film> films;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SectionHeader(
          'Coming soon',
          actionLabel: 'Calendar',
          onAction: () => context.push<void>(const UpcomingPage()),
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
        ),
      ),
      SizedBox(
        height: 202,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: films.length,
          separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
          itemBuilder: (context, i) => InkWell(
            onTap: () => context.push<void>(FilmPage(filmId: films[i].id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Poster(films[i])),
                const SizedBox(height: 6),
                Text(
                  Fmt.dayMonth(films[i].releasedOn),
                  style: context.text.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: Gap.lg),
    ],
  );
}
