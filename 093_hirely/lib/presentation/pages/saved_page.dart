import 'package:hirely/core/core.dart';

import '../../domain/job.dart';
import '../../domain/job_filter.dart';
import '../widgets/blocks.dart';
import '../widgets/job_card.dart';
import 'search_page.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<CollectionCubit<Job>>();
    final searches = context.watch<CollectionCubit<SavedSearch>>();
    final saved = context.watch<CollectionCubit<SavedJob>>().items.toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final items = [for (final s in saved) ?jobs.byId(s.id)];
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          SectionHeader(
            'Searches (${searches.items.length})',
            padding: const EdgeInsets.only(bottom: 10),
          ),
          if (searches.items.isEmpty)
            const AppCard(
              child: Text('Save a search to hear about new matches.'),
            )
          else
            RowGroup(
              children: [
                for (final s in searches.items)
                  _SearchRow(s, fresh: s.newMatches(jobs.items, now)),
              ],
            ),
          SectionHeader('Jobs (${items.length})'),
          if (items.isEmpty)
            const AppCard(
              child: Text('Tap the bookmark on a job to keep it here.'),
            ),
          for (final job in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: JobCard(job),
            ),
        ],
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow(this.search, {required this.fresh});

  final SavedSearch search;
  final int fresh;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionCubit<SavedSearch>>();
    return InfoTile(
      leading: const IconTile(Icons.manage_search_rounded),
      title: search.name,
      subtitle: fresh == 0
          ? search.filter.summary
          : '$fresh new since last visit',
      subtitleColor: fresh == 0 ? null : context.colors.primary,
      onTap: () {
        cubit.update(search.copyWith(lastSeen: DateTime.now()));
        context.push<void>(SearchPage(initial: search.filter));
      },
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: search.alerts ? 'Turn alerts off' : 'Turn alerts on',
            onPressed: () =>
                cubit.update(search.copyWith(alerts: !search.alerts)),
            icon: Icon(
              search.alerts
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Delete search',
            onPressed: () {
              cubit.remove(search.id);
              context.undoToast('Search deleted', () => cubit.add(search));
            },
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
