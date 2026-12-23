import 'package:cinelog/core/core.dart';

import '../../domain/community.dart';
import '../../domain/film.dart';
import '../cubits/preferences_cubit.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import 'film_page.dart';

/// Releases and friends' ratings that concern the user's films.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.activity;
    final seenAt = context.prefs.activitySeenAt;
    final films = {for (final f in context.all<Film>()) f.id: f};
    bool isUnseen(Activity a) => seenAt == null || a.at.isAfter(seenAt);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: items.any(isUnseen)
                ? context.read<PreferencesCubit>().markActivitySeen
                : null,
            icon: const Icon(Icons.done_all_rounded),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing new',
              message:
                  'Openings on your watchlist and friends\' ratings land here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                for (final item in items)
                  _ActivityTile(
                    item,
                    film: films[item.filmId]!,
                    isUnseen: isUnseen(item),
                  ),
              ],
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(this.item, {required this.film, required this.isUnseen});

  final Activity item;
  final Film film;
  final bool isUnseen;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => context.push<void>(FilmPage(filmId: film.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: 44, child: Poster(film, radius: 4)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: isUnseen ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.kind == ActivityKind.comingSoon
                      ? item.body
                      : '${item.body} · ${Fmt.ago(item.at)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isUnseen)
            Icon(Icons.circle, size: 9, color: context.colors.primary),
        ],
      ),
    ),
  );
}
