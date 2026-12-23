import 'package:comicverse/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/library.dart';
import '../cubits/reader_prefs.dart';
import '../widgets/comic_cover.dart';
import '../widgets/continue_panel.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'inbox_page.dart';
import 'insights_page.dart';
import 'issue_page.dart';
import 'list_page.dart';
import 'reader_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('COMICVERSE'),
      actions: [
        const _InboxButton(),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const ReaderSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: LibraryView(
      builder: (context, library) {
        final now = DateTime.now();
        final fresh =
            library.series
                .where(
                  (s) => s
                      .releaseDate(s.issuesOut(now))
                      .isAfter(now.subtract(const Duration(days: 9))),
                )
                .toList()
              ..sort((a, b) => a.title.compareTo(b.title));
        final lists = library.lists
            .where((l) => library.nextInList(l, now) != null)
            .toList();
        final current = library.inProgress;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
          children: [
            if (current.isNotEmpty)
              ContinuePanel(library: library, record: current.first)
            else
              StartPanel(series: library.series.firstOrNull),
            if (current.length > 1)
              for (final record in current.skip(1).take(2))
                IssueRow(
                  series: library.seriesOf(record.ref.seriesId)!,
                  issue: record.ref.issue,
                  subtitle:
                      'Page ${record.page + 1} of $pagesPerIssue, '
                      '${Fmt.ago(record.updatedAt)}',
                  trailing: const Icon(Icons.play_arrow_rounded),
                  onTap: () => context.push<void>(ReaderPage(ref: record.ref)),
                ),
            const SizedBox(height: 16),
            _WeekStrip(library: library),
            if (fresh.isNotEmpty) ...[
              CaptionHeader(
                'New this week',
                actionLabel: 'Browse all',
                onAction: () => AppShell.goTo(context, 1),
              ),
              SizedBox(
                height: 208,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: fresh.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => _FreshIssue(
                    series: fresh[i],
                    issue: fresh[i].issuesOut(now),
                  ),
                ),
              ),
            ],
            if (lists.isNotEmpty) ...[
              CaptionHeader(
                'Next in your lists',
                actionLabel: 'All lists',
                onAction: () => AppShell.goTo(context, 4),
              ),
              for (final list in lists) _NextInList(library, list),
            ],
          ],
        );
      },
    ),
  );
}

class _InboxButton extends StatelessWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<ReaderPrefsCubit>().state;
    final count = alertsFor(
      context.watchLibrary(),
      now: DateTime.now(),
      budgetCents: prefs.budgetCents,
      dismissed: prefs.dismissed,
    ).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final waiting = library.waitingAtShop(now).length;
    return Row(
      children: [
        Expanded(
          child: InkPanel(
            onTap: () => AppShell.goTo(context, 3),
            color: waiting > 0 ? context.colors.primary : null,
            child: Figure(
              label: 'waiting at your shop',
              value: waiting == 1 ? '1 issue' : '$waiting issues',
              color: waiting > 0 ? context.colors.onPrimary : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkPanel(
            onTap: () => context.push<void>(const InsightsPage()),
            child: Figure(
              label: 'read this week',
              value: '${library.readPerWeek(1, now).single} finished',
            ),
          ),
        ),
      ],
    );
  }
}

class _FreshIssue extends StatelessWidget {
  const _FreshIssue({required this.series, required this.issue});

  final Series series;
  final int issue;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(IssuePage(ref: IssueRef(series.id, issue))),
    child: SizedBox(
      width: 122,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ComicCover(series: series, issue: issue),
          ),
          const SizedBox(height: 6),
          Text(
            '${series.genre}, ${Fmt.money(series.priceCents / 100)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _NextInList extends StatelessWidget {
  const _NextInList(this.library, this.list);

  final Library library;
  final ReadingList list;

  @override
  Widget build(BuildContext context) {
    final next = library.nextInList(list, DateTime.now())!;
    return IssueRow(
      series: library.seriesOf(next.seriesId)!,
      issue: next.issue,
      subtitle:
          '${list.name}, ${library.readInList(list)} of '
          '${list.issues.length} read',
      trailing: IconButton(
        tooltip: 'Read next issue',
        onPressed: () => context.push<void>(ReaderPage(ref: next)),
        icon: const Icon(Icons.play_arrow_rounded),
      ),
      onTap: () => context.push<void>(ListPage(id: list.id)),
    );
  }
}
