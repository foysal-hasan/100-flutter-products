import 'package:cinelog/core/core.dart';

import '../../domain/badges.dart';
import '../../domain/film.dart';
import '../../domain/film_list.dart';
import '../../domain/stats.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import '../widgets/list_card.dart';
import 'badges_page.dart';
import 'cinelog_settings_page.dart';
import 'lists_page.dart';
import 'stats_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountCubit>().state.user;
    final diary = context.diary;
    final films = context.all<Film>();
    final stats = FilmStats(diary.entries, films);
    final badges = computeBadges(diary, films, now: DateTime.now());
    final favourites = films.where((f) => f.isFavourite).toList();
    final lists = context.all<FilmList>();
    return Scaffold(
      appBar: AppBar(
        title: Text(user?.name ?? 'Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const CinelogSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  value: '${stats.entries.length}',
                  label: 'Viewings',
                ),
              ),
              Expanded(
                child: StatTile(
                  value: '${stats.minutes ~/ 60} h',
                  label: 'Watched',
                ),
              ),
              Expanded(
                child: StatTile(
                  value: stats.averageStars.toStringAsFixed(1),
                  label: 'Average',
                ),
              ),
            ],
          ),
          const SectionHeader('Favourites'),
          if (favourites.isEmpty)
            const Text('Tap the heart on a film to show it here.')
          else
            Row(
              spacing: 10,
              children: [
                for (var i = 0; i < 4; i++)
                  Expanded(
                    child: i < favourites.length
                        ? PosterCard(favourites[i])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          const SizedBox(height: Gap.lg),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bar_chart_rounded),
                  title: const Text('Year in film'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(const StatsPage()),
                ),
                const Divider(indent: 16),
                ListTile(
                  leading: const Icon(Icons.military_tech_outlined),
                  title: const Text('Badges'),
                  subtitle: Text(
                    '${badges.where((b) => b.isEarned).length} of '
                    '${badges.length} earned',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(const BadgesPage()),
                ),
              ],
            ),
          ),
          SectionHeader(
            'Lists',
            actionLabel: 'All lists',
            onAction: () => context.push<void>(const ListsPage()),
          ),
          for (final list in lists.take(3)) ListCard(list),
        ],
      ),
    );
  }
}
