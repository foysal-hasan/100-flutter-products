import 'package:calmspace/core/core.dart';

import '../../domain/wellbeing.dart';
import 'journal_entry_page.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prompt = JournalEntry.promptFor(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      body: CollectionView<JournalEntry>(
        builder: (context, items) {
          final query = _search.text.trim().toLowerCase();
          final entries = [
            for (final e in items)
              if ('${e.prompt} ${e.text}'.toLowerCase().contains(query)) e,
          ]..sort((a, b) => b.date.compareTo(a.date));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              AppCard(
                color: context.colors.tertiary.withValues(alpha: 0.22),
                onTap: () =>
                    context.push<void>(JournalEntryPage(prompt: prompt)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(prompt, style: context.text.headlineSmall),
                    const SizedBox(height: Gap.md),
                    const Row(
                      spacing: Gap.sm,
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        Text('Write a few lines'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.lg),
              if (items.isNotEmpty)
                SearchField(
                  controller: _search,
                  hint: 'Search your words',
                  onChanged: (_) => setState(() {}),
                ),
              if (items.isEmpty)
                const EmptyState(
                  icon: Icons.menu_book_rounded,
                  title: 'A blank page',
                  message: 'Nobody reads this but you.',
                )
              else if (entries.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No entries match',
                  actionLabel: 'Clear search',
                  onAction: () => setState(_search.clear),
                ),
              for (final entry in entries) _EntryCard(entry),
            ],
          );
        },
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard(this.entry);

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.md),
    child: AppCard(
      onTap: () => context.push<void>(
        JournalEntryPage(prompt: entry.prompt, entry: entry),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Fmt.weekday(entry.date),
            style: context.text.labelMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Gap.xs),
          Text(entry.prompt, style: context.text.titleSmall),
          const SizedBox(height: Gap.xs),
          Text(
            entry.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyLarge,
          ),
        ],
      ),
    ),
  );
}
