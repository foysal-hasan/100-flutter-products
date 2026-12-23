import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../cubits/reader_prefs.dart';
import '../widgets/comic_cover.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'issue_page.dart';
import 'manage_pulls_page.dart';
import 'settings_page.dart';

/// What to collect now, what is coming, and what it costs this month.
class PullsPage extends StatelessWidget {
  const PullsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pull list'),
      actions: [
        IconButton(
          tooltip: 'Manage series',
          onPressed: () => context.push<void>(const ManagePullsPage()),
          icon: const Icon(Icons.checklist_rounded),
        ),
      ],
    ),
    body: LibraryView(
      builder: (context, library) {
        final now = DateTime.now();
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        final waiting = library.waitingAtShop(now);
        final upcoming = releasesBetween(
          library.series,
          const [],
          tomorrow,
          DateTime(now.year, now.month, now.day + 57),
        );
        final settled = releasesBetween(
          library.series,
          library.orders,
          DateTime(now.year, now.month, now.day - 90),
          tomorrow,
        ).where((r) => r.order != null).toList().reversed.take(8);
        if (waiting.isEmpty && upcoming.isEmpty && settled.isEmpty) {
          return EmptyState(
            icon: Icons.bookmark_border_rounded,
            title: 'Nothing on order',
            message: 'Pull a series and its new issues show up here.',
            actionLabel: 'Choose series',
            onAction: () => context.push<void>(const ManagePullsPage()),
          );
        }
        DateTime? day;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
          children: [
            _BudgetPanel(library: library),
            if (waiting.isNotEmpty) ...[
              CaptionHeader('Ready at your shop, ${waiting.length}'),
              for (final release in waiting) _WaitingCard(release: release),
            ],
            if (upcoming.isNotEmpty) const CaptionHeader('Coming up'),
            for (final release in upcoming) ...[
              if (day != release.date)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    Fmt.pattern('EEEE, d MMMM', day = release.date),
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              _ReleaseRow(release: release),
            ],
            if (settled.isNotEmpty) const CaptionHeader('Recent decisions'),
            for (final release in settled)
              _ReleaseRow(
                release: release,
                trailing: IconButton(
                  tooltip: 'Undo decision',
                  onPressed: () {
                    LibraryActions.of(context).reopen(release.ref);
                    context.toast('Back on hold at your shop');
                  },
                  icon: const Icon(Icons.undo_rounded),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _BudgetPanel extends StatelessWidget {
  const _BudgetPanel({required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final budget = context.watch<ReaderPrefsCubit>().state.budgetCents;
    final spend = monthlySpendCents(library.series, library.orders, now);
    final isOver = budget > 0 && spend > budget;
    return InkPanel(
      onTap: () => context.push<void>(const ReaderSettingsPage()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${Fmt.pattern('MMMM', now)} pulls',
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(
            Fmt.money(spend / 100),
            style: context.text.headlineMedium?.copyWith(
              color: isOver ? context.colors.error : null,
            ),
          ),
          if (budget > 0) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (spend / budget).clamp(0, 1),
              minHeight: 10,
              color: isOver ? context.colors.error : null,
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: 8),
            Text(
              isOver
                  ? '${Fmt.money((spend - budget) / 100)} over your '
                        '${Fmt.money(budget / 100)} budget'
                  : '${Fmt.money((budget - spend) / 100)} left of '
                        '${Fmt.money(budget / 100)}',
              style: context.text.bodyMedium,
            ),
          ] else
            const Text('Set a monthly budget in Settings'),
        ],
      ),
    );
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard({required this.release});

  final Release release;

  void _pickUp(BuildContext context) {
    final actions = LibraryActions.of(context)
      ..pickUp(release, context.read<ReaderPrefsCubit>().state.defaultGrade);
    context.undoable(
      'Added to your longbox',
      () => actions.reopen(release.ref),
    );
  }

  void _skip(BuildContext context) {
    final actions = LibraryActions.of(context)..skip(release);
    context.undoable('Issue skipped', () => actions.reopen(release.ref));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: InkPanel(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        children: [
          IssueRow(
            series: release.series,
            issue: release.issue,
            subtitle: 'Out since ${Fmt.weekday(release.date)}',
            trailing: Text(
              Fmt.money(release.series.priceCents / 100),
              style: context.text.titleMedium,
            ),
            onTap: () => context.push<void>(IssuePage(ref: release.ref)),
          ),
          const SizedBox(height: 4),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _skip(context),
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => _pickUp(context),
                  child: const Text('Picked up'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ReleaseRow extends StatelessWidget {
  const _ReleaseRow({required this.release, this.trailing});

  final Release release;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => IssueRow(
    series: release.series,
    issue: release.issue,
    subtitle: trailing == null
        ? release.series.writer
        : '${release.statusAt(DateTime.now()).label} '
              '${Fmt.dayMonth(release.order!.resolvedAt)}',
    trailing:
        trailing ??
        Text(
          Fmt.money(release.series.priceCents / 100),
          style: context.text.titleSmall,
        ),
    onTap: () => context.push<void>(IssuePage(ref: release.ref)),
  );
}
