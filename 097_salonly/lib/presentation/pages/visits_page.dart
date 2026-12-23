import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/visit_card.dart';
import 'catalogue_page.dart';

class VisitsPage extends StatelessWidget {
  const VisitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final upcoming = salon.mine.where((v) => v.isActive).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final past = salon.mine.where((v) => !v.isActive).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final year = past.where(
      (v) =>
          v.status == VisitStatus.completed &&
          v.start.year == DateTime.now().year,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Your visits')),
      body: CollectionView<Visit>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const SectionHeader(
              'Upcoming',
              padding: EdgeInsets.only(top: 4, bottom: Gap.md),
            ),
            if (upcoming.isEmpty)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.md,
                  children: [
                    Text(
                      'Nothing booked. When did you last take an hour?',
                      style: context.text.bodyLarge,
                    ),
                    FilledButton(
                      onPressed: () =>
                          context.push<void>(const CataloguePage()),
                      child: const Text('Browse the menu'),
                    ),
                  ],
                ),
              ),
            for (final v in upcoming)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: VisitCard(v),
              ),
            if (salon.waitlist.isNotEmpty) ...[
              const SectionHeader('Waitlist'),
              for (final w in salon.waitlist)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.sm),
                  child: _WaitlistTile(w, salon),
                ),
            ],
            SectionHeader(
              'History',
              actionLabel: year.isEmpty
                  ? null
                  : '${year.length} this year · '
                        '${money(year.fold(0, (s, v) => s + v.dueCents))}',
            ),
            if (past.isEmpty) const Text('Finished visits appear here.'),
            for (final v in past)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: VisitCard(v),
              ),
          ],
        ),
      ),
    );
  }
}

class _WaitlistTile extends StatelessWidget {
  const _WaitlistTile(this.entry, this.salon);

  final WaitlistEntry entry;
  final Salon salon;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.hourglass_top_rounded),
      title: Text(salon.service(entry.serviceId)?.name ?? 'Service'),
      subtitle: Text(
        '${Fmt.weekday(entry.day)} · '
        '${entry.artistId.isEmpty ? 'any artist' : salon.artistName(entry.artistId)}',
      ),
      trailing: IconButton(
        tooltip: 'Leave waitlist',
        onPressed: () => context.removeWithUndo<WaitlistEntry>(
          entry,
          'You left the waitlist',
        ),
        icon: const Icon(Icons.close_rounded),
      ),
    ),
  );
}
