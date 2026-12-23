import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'issue_page.dart';
import 'series_page.dart';

/// Missing issues of every run the user started, with the cost to complete it.
class GapsPage extends StatelessWidget {
  const GapsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final now = DateTime.now();
    final gaps =
        [
            for (final s in library.series)
              (series: s, missing: library.missingIssues(s, now)),
          ].where((g) => g.missing.isNotEmpty).toList()
          ..sort((a, b) => a.missing.length.compareTo(b.missing.length));
    return Scaffold(
      appBar: AppBar(title: const Text('Missing issues')),
      body: gaps.isEmpty
          ? const EmptyState(
              icon: Icons.verified_rounded,
              title: 'Every run is complete',
              message: 'Gaps appear here when you own part of a series.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
              itemCount: gaps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _GapCard(
                series: gaps[i].series,
                missing: gaps[i].missing,
                owned: library.ownedIssues(gaps[i].series.id).length,
              ),
            ),
    );
  }
}

class _GapCard extends StatelessWidget {
  const _GapCard({
    required this.series,
    required this.missing,
    required this.owned,
  });

  final Series series;
  final List<int> missing;
  final int owned;

  @override
  Widget build(BuildContext context) {
    final cost = missing.fold<int>(
      0,
      (sum, issue) => sum + guideValueCents(series, issue, Grade.nearMint),
    );
    return InkPanel(
      onTap: () => context.push<void>(SeriesPage(id: series.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(series.title, style: context.text.titleMedium),
              ),
              Text(
                '$owned of ${owned + missing.length}',
                style: context.text.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: owned / (owned + missing.length),
            minHeight: 8,
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final issue in missing)
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text('#$issue'),
                  onPressed: () => context.push<void>(
                    IssuePage(ref: IssueRef(series.id, issue)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'About ${Fmt.money(cost / 100)} to complete in near mint',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
