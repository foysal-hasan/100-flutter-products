import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/stats.dart';
import '../../domain/viewing.dart';
import '../film_context.dart';
import '../widgets/diary_calendar.dart';
import '../widgets/film_widgets.dart';
import '../widgets/review_text.dart';
import 'activity_page.dart';
import 'film_page.dart';
import 'stats_page.dart';

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  bool _showsCalendar = false;
  String? _tag;

  @override
  Widget build(BuildContext context) {
    final seenAt = context.prefs.activitySeenAt;
    final unseen = context.activity
        .where((a) => seenAt == null || a.at.isAfter(seenAt))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary'),
        actions: [
          IconButton(
            tooltip: _showsCalendar ? 'Show list' : 'Show calendar',
            onPressed: () => setState(() => _showsCalendar = !_showsCalendar),
            icon: Icon(
              _showsCalendar
                  ? Icons.view_agenda_outlined
                  : Icons.calendar_month_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Activity',
            onPressed: () => context.push<void>(const ActivityPage()),
            icon: Badge.count(
              count: unseen,
              isLabelVisible: unseen > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
      body: CollectionView<Film>(
        builder: (context, films) {
          final diary = context.diary;
          if (diary.entries.isEmpty) {
            return EmptyState(
              icon: Icons.local_movies_outlined,
              title: 'Your diary is empty',
              message: 'Log a film after you watch it.',
              actionLabel: 'Browse films',
              onAction: () => AppShell.goTo(context, 1),
            );
          }
          if (_showsCalendar) return DiaryCalendar(diary: diary, films: films);
          return _EntryList(
            diary: diary,
            films: films,
            tag: _tag,
            onTag: (tag) => setState(() => _tag = tag),
          );
        },
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.diary,
    required this.films,
    required this.tag,
    required this.onTag,
  });

  final Diary diary;
  final List<Film> films;
  final String? tag;
  final ValueChanged<String?> onTag;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final f in films) f.id: f};
    final tags = {for (final v in diary.entries) ...v.tags}.toList()..sort();
    final shown = [
      for (final v in diary.entries)
        if (byId[v.filmId] case final film?)
          if (tag == null || v.tags.contains(tag)) (v, film),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _GoalCard(diary),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: Gap.lg),
          ChoiceChips<String?>(
            values: [null, ...tags],
            selected: tag,
            labelOf: (t) => t ?? 'All entries',
            onSelected: onTag,
          ),
        ],
        for (final (i, (viewing, film)) in shown.indexed) ...[
          if (i == 0 ||
              shown[i - 1].$1.on.month != viewing.on.month ||
              shown[i - 1].$1.on.year != viewing.on.year)
            SectionHeader(
              Fmt.pattern('MMMM y', viewing.on),
              padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xs),
            ),
          DiaryEntry(
            viewing: viewing,
            film: film,
            isRewatch: diary.isRewatch(viewing),
          ),
        ],
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard(this.diary);

  final Diary diary;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final goal = YearGoal(
      target: context.prefs.yearlyGoal,
      watched: diary.inYear(now.year).length,
      on: now,
    );
    return AppCard(
      onTap: () => context.push<void>(const StatsPage()),
      child: Row(
        children: [
          ProgressRing(
            value: goal.progress,
            size: 68,
            thickness: 7,
            child: Text('${goal.watched}', style: context.text.titleLarge),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${goal.watched} of ${goal.target} films in ${now.year}',
                  style: context.text.titleMedium,
                ),
                Text(
                  goal.summary,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class DiaryEntry extends StatelessWidget {
  const DiaryEntry({
    super.key,
    required this.viewing,
    required this.film,
    required this.isRewatch,
  });

  final Viewing viewing;
  final Film film;
  final bool isRewatch;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => context.push<void>(FilmPage(filmId: film.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Text('${viewing.on.day}', style: context.text.headlineSmall),
                Text(
                  Fmt.pattern('EEE', viewing.on),
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          SizedBox(width: 64, child: Poster(film, radius: 5)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  film.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(height: 1.2),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    RatingStars(viewing.stars, size: 17),
                    if (isRewatch) ...[
                      const SizedBox(width: Gap.sm),
                      Icon(
                        Icons.replay_rounded,
                        size: 16,
                        semanticLabel: 'Rewatch',
                        color: context.colors.onSurfaceVariant,
                      ),
                    ],
                    if (viewing.venue == Venue.cinema) ...[
                      const SizedBox(width: Gap.sm),
                      Icon(
                        Icons.theaters_rounded,
                        size: 16,
                        semanticLabel: 'At the cinema',
                        color: context.colors.onSurfaceVariant,
                      ),
                    ],
                  ],
                ),
                if (viewing.review.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  ReviewText(
                    viewing.review,
                    hasSpoilers: viewing.hasSpoilers,
                    maxLines: 2,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
