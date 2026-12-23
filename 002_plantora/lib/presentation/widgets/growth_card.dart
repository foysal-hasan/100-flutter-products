import 'package:plantora/core/core.dart';

import '../../domain/garden.dart';
import '../garden_desk.dart';
import '../pages/journal_form_page.dart';

/// Height chart and notes of one plant.
class GrowthSection extends StatelessWidget {
  const GrowthSection({super.key, required this.plant});

  final GardenPlant plant;

  @override
  Widget build(BuildContext context) {
    final entries = journalOf(
      context.watch<CollectionCubit<JournalEntry>>().items,
      plant.id,
    );
    void addNote() => context.push<void>(
      JournalFormPage(plant: plant, last: entries.lastOrNull),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader('Journal', actionLabel: 'Add note', onAction: addNote),
        if (entries.isEmpty)
          Text(
            'Measure it now and see how far it has come next spring.',
            style: context.text.bodyLarge,
          ),
        if (entries.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: _GrowthChart(entries),
          ),
        for (final entry in entries.reversed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _EntryTile(plant, entry),
          ),
      ],
    );
  }
}

class _GrowthChart extends StatelessWidget {
  const _GrowthChart(this.entries);

  final List<JournalEntry> entries;

  @override
  Widget build(BuildContext context) {
    final grown = entries.last.heightCm - entries.first.heightCm;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${Fmt.number(entries.last.heightCm)} cm tall',
            style: context.text.titleLarge,
          ),
          Text(
            '${grown >= 0 ? '+' : ''}${Fmt.number(grown)} cm since '
            '${Fmt.date(entries.first.at)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          LineChart(
            values: [for (final entry in entries) entry.heightCm],
            height: 110,
            labels: [
              Fmt.pattern('MMM', entries.first.at),
              Fmt.pattern('MMM', entries.last.at),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.plant, this.entry);

  final GardenPlant plant;
  final JournalEntry entry;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${Fmt.date(entry.at)}, ${entry.healthLabel.toLowerCase()}, '
                '${Fmt.number(entry.heightCm)} cm',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(entry.note, style: context.text.bodyLarge),
            ],
          ),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'Note options',
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => context.push<void>(
                JournalFormPage(plant: plant, existing: entry),
              ),
              child: const Text('Edit'),
            ),
            PopupMenuItem(
              value: () => GardenDesk.of(context).removeEntry(entry),
              child: const Text('Delete'),
            ),
          ],
        ),
      ],
    ),
  );
}
