import 'package:classmate/core/core.dart';

import '../../domain/planner.dart';
import '../../domain/term.dart';
import '../planner_context.dart';
import '../widgets/period_sheet.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final terms = planner.terms.toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final breaks = planner.breaks.toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return Scaffold(
      appBar: AppBar(title: const Text('Terms and breaks')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SectionHeader(
            'Terms',
            actionLabel: 'Add term',
            onAction: () => context.sheet<void>((_) => const TermSheet()),
            padding: const EdgeInsets.only(bottom: 12),
          ),
          if (terms.isEmpty)
            const EmptyState(
              icon: Icons.date_range_outlined,
              title: 'No terms',
              message: 'Lessons only appear between term dates.',
            ),
          for (final t in terms) _TermCard(term: t, planner: planner),
          SectionHeader(
            'Breaks',
            actionLabel: 'Add break',
            onAction: () => context.sheet<void>((_) => const BreakSheet()),
            padding: const EdgeInsets.only(top: 14, bottom: 12),
          ),
          if (breaks.isEmpty)
            Text(
              'Lessons are hidden on break days.',
              style: context.text.bodyMedium,
            )
          else
            Card(
              child: Column(
                children: [
                  for (final b in breaks)
                    ListTile(
                      leading: Icon(
                        Icons.beach_access_rounded,
                        color: context.colors.tertiary,
                      ),
                      title: Text(b.name),
                      subtitle: Text(
                        '${Fmt.dayMonth(b.start)} to ${Fmt.dayMonth(b.end)}',
                      ),
                      trailing: b.end.dateOnly.isBefore(planner.now.dateOnly)
                          ? const Pill('Past')
                          : null,
                      onTap: () => context.sheet<void>(
                        (_) => BreakSheet(schoolBreak: b),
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

class _TermCard extends StatelessWidget {
  const _TermCard({required this.term, required this.planner});

  final Term term;
  final Planner planner;

  @override
  Widget build(BuildContext context) {
    final now = planner.now;
    final gpa = planner.gpaIn(term);
    final isCurrent = term.id == planner.term?.id;
    final upcoming = term.start.isAfter(now);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => context.sheet<void>((_) => TermSheet(term: term)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(term.name, style: context.text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${Fmt.date(term.start)} to ${Fmt.date(term.end)}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
                if (upcoming)
                  const Pill('Upcoming')
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        gpa?.toStringAsFixed(2) ?? '--',
                        style: context.text.titleLarge,
                      ),
                      Text('${planner.creditsIn(term)} credits', style: muted),
                    ],
                  ),
              ],
            ),
            if (isCurrent && !upcoming) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: term.progress(now),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Current term, ${Fmt.percent(term.progress(now))} complete',
                style: muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
