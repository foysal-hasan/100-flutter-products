import 'dart:math';

import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/tonight.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import 'film_page.dart';

/// Picks a film from the watchlist within the evening's limits.
class TonightPage extends StatefulWidget {
  const TonightPage({super.key});

  @override
  State<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends State<TonightPage> {
  final _random = Random();
  TonightFilter _filter = const TonightFilter();
  Film? _pick;

  void _change(TonightFilter next) => setState(() {
    _filter = next;
    _pick = null;
  });

  @override
  Widget build(BuildContext context) {
    final candidates = _filter.candidates(
      context.all<Film>(),
      services: context.prefs.services,
      now: DateTime.now(),
    );
    final pick = _pick;
    return Scaffold(
      appBar: AppBar(title: const Text('Tonight')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: candidates.isEmpty
              ? null
              : () => setState(
                  () => _pick = pickTonight(candidates, _random, except: pick),
                ),
          icon: const Icon(Icons.casino_outlined),
          label: Text(
            candidates.isEmpty
                ? 'Nothing fits'
                : pick == null
                ? 'Pick from ${candidates.length}'
                : 'Pick another',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: pick == null
                ? _Fan(films: candidates.take(3).toList())
                : _Choice(pick, key: ValueKey(pick.id)),
          ),
          const SectionHeader('Time you have'),
          ChoiceChips<int?>(
            values: const [null, 95, 110, 130],
            selected: _filter.maxMinutes,
            labelOf: (m) => m == null ? 'All evening' : 'Up to $m min',
            onSelected: (m) => _change(_filter.copyWith(maxMinutes: () => m)),
          ),
          const SectionHeader('In the mood for'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final genre in Genre.values)
                FilterChip(
                  label: Text(
                    genre.label,
                    style: TextStyle(
                      color: _filter.genres.contains(genre)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: _filter.genres.contains(genre),
                  onSelected: (selected) => _change(
                    _filter.copyWith(
                      genres: selected
                          ? {..._filter.genres, genre}
                          : ({..._filter.genres}..remove(genre)),
                    ),
                  ),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Only on my services'),
            subtitle: Text(context.prefs.services.join(', ')),
            value: _filter.myServicesOnly,
            onChanged: (v) => _change(_filter.copyWith(myServicesOnly: v)),
          ),
        ],
      ),
    );
  }
}

/// Three overlapping posters, before a film was picked.
class _Fan extends StatelessWidget {
  const _Fan({required this.films});

  final List<Film> films;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 250,
    child: films.isEmpty
        ? const EmptyState(
            icon: Icons.nights_stay_outlined,
            title: 'Nothing fits tonight',
            message: 'Give it more time or another mood.',
          )
        : Stack(
            alignment: Alignment.center,
            children: [
              for (final (i, film) in films.indexed.toList().reversed)
                Transform.translate(
                  offset: Offset(switch (i) {
                    0 => 0,
                    1 => -84,
                    _ => 84,
                  }, 0),
                  child: Transform.rotate(
                    angle: switch (i) {
                      0 => 0,
                      1 => -.14,
                      _ => .14,
                    },
                    child: SizedBox(
                      width: i == 0 ? 138 : 118,
                      child: Poster(film, radius: 8),
                    ),
                  ),
                ),
            ],
          ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.film, {super.key});

  final Film film;

  @override
  Widget build(BuildContext context) {
    final waiting = DateTime.now().difference(film.watchlistedAt!).inDays;
    return AppCard(
      onTap: () => context.push<void>(FilmPage(filmId: film.id)),
      child: Row(
        children: [
          SizedBox(width: 136, child: Poster(film, radius: 8)),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(film.title, style: context.text.headlineSmall),
                const SizedBox(height: Gap.xs),
                Text(
                  '${film.minutes} min · ${film.genre.label}\n'
                  '${film.services.isEmpty ? 'In cinemas' : 'On ${film.services.join(', ')}'}',
                ),
                const SizedBox(height: Gap.md),
                Text(
                  'On your list for $waiting days. Tonight is the night.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
