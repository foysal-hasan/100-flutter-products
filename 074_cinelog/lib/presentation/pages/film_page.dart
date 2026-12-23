import 'package:cinelog/core/core.dart';

import '../../domain/community.dart';
import '../../domain/film.dart';
import '../film_context.dart';
import '../widgets/add_to_list_sheet.dart';
import '../widgets/film_widgets.dart';
import '../widgets/member_review_card.dart';
import '../widgets/poster_painter.dart';
import '../widgets/viewing_card.dart';
import 'log_page.dart';
import 'person_page.dart';

class FilmPage extends StatelessWidget {
  const FilmPage({super.key, required this.filmId});

  final String filmId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Film>>();
    final film = cubit.byId(filmId);
    if (film == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.movie_outlined,
          title: 'Film unavailable',
        ),
      );
    }
    final now = DateTime.now();
    final diary = context.diary;
    final viewings = diary.of(film.id);
    final reviews =
        context
            .all<MemberReview>()
            .where((r) => r.filmId == film.id && r.text.isNotEmpty)
            .toList()
          ..sort((a, b) => b.likes.compareTo(a.likes));
    final isOut = film.isReleased(now);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.scrolledUnder)
              ? context.colors.surface
              : Colors.transparent,
        ),
        actions: [
          IconButton(
            tooltip: film.isFavourite ? 'Remove favourite' : 'Mark favourite',
            onPressed: () => cubit.update(film.toggledFavourite()),
            icon: Icon(
              film.isFavourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              color: film.isFavourite ? context.colors.primary : null,
            ),
          ),
          IconButton(
            tooltip: 'Add to list',
            onPressed: () =>
                context.sheet<void>((_) => AddToListSheet(filmId: film.id)),
            icon: const Icon(Icons.playlist_add_rounded),
          ),
          IconButton(
            tooltip: film.onWatchlist
                ? 'Remove from watchlist'
                : 'Add to watchlist',
            onPressed: () => cubit.update(film.toggledWatchlist(now)),
            icon: Icon(
              film.onWatchlist
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: film.onWatchlist ? context.colors.tertiary : null,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: isOut
              ? () => context.push<void>(LogPage(film: film))
              : null,
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(
            !isOut
                ? 'Opens ${Fmt.date(film.releasedOn)}'
                : viewings.isEmpty
                ? 'Log this film'
                : 'Log a rewatch',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _Header(film),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (film.tagline.isNotEmpty) ...[
                  Text(
                    film.tagline,
                    style: context.text.titleLarge?.copyWith(
                      color: context.colors.tertiary,
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                ],
                Text(
                  film.synopsis,
                  style: context.text.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: Gap.lg),
                _Services(film),
                if (viewings.isNotEmpty) ...[
                  SectionHeader(
                    viewings.length == 1
                        ? 'Your entry'
                        : 'Your ${viewings.length} viewings',
                  ),
                  for (final v in viewings)
                    ViewingCard(
                      viewing: v,
                      isRewatch: diary.isRewatch(v),
                      onEdit: () =>
                          context.push<void>(LogPage(film: film, existing: v)),
                    ),
                ],
                const SectionHeader('Cast and crew'),
                _PersonTile(name: film.director, role: 'Director'),
                for (final c in film.cast)
                  _PersonTile(name: c.name, role: c.role),
                if (reviews.isNotEmpty) const SectionHeader('From members'),
                for (final r in reviews) MemberReviewCard(r, showFilm: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.film);

  final Film film;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 336,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.35),
            child: SizedBox(
              width: 200,
              height: 300,
              child: CustomPaint(
                painter: PosterPainter(
                  motif: film.motif,
                  color: Color(film.colorValue),
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: const Alignment(0, .85),
              colors: [
                context.colors.surface.withValues(alpha: .35),
                context.colors.surface,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(width: 126, child: Poster(film, radius: 8)),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      film.title,
                      style: context.text.headlineSmall?.copyWith(height: 1.1),
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(
                      '${film.year} · ${film.minutes} min',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    Wrap(
                      spacing: Gap.sm,
                      runSpacing: Gap.xs,
                      children: [
                        Pill(film.genre.label, color: film.genre.color),
                        if (film.communityStars > 0)
                          Pill(
                            film.communityStars.toStringAsFixed(1),
                            icon: Icons.star_rounded,
                            color: context.colors.tertiary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Services extends StatelessWidget {
  const _Services(this.film);

  final Film film;

  @override
  Widget build(BuildContext context) {
    final mine = context.prefs.services;
    return Wrap(
      spacing: Gap.sm,
      runSpacing: Gap.sm,
      children: [
        if (film.services.isEmpty)
          const Pill('In cinemas only', icon: Icons.theaters_rounded),
        for (final service in film.services)
          Pill(
            mine.contains(service) ? '$service, included' : service,
            icon: mine.contains(service)
                ? Icons.check_rounded
                : Icons.play_circle_outline_rounded,
            color: mine.contains(service)
                ? const Color(0xFF3FB984)
                : context.colors.onSurfaceVariant,
          ),
      ],
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.name, required this.role});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Avatar(name, size: 42),
    title: Text(name),
    subtitle: Text(role),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(PersonPage(name: name)),
  );
}
