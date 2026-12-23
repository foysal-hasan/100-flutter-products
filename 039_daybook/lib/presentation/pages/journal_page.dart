import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../widgets/entry_tile.dart';
import '../widgets/journal_picker.dart';
import '../widgets/today_cards.dart';
import 'daybook_settings_page.dart';
import 'entry_editor_page.dart';
import 'journals_page.dart';
import 'search_page.dart';

/// Today at a glance, then every entry grouped by month.
class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  String? _journalId;

  @override
  Widget build(BuildContext context) {
    final journals = context.watch<CollectionCubit<Journal>>();
    final journalId = journals.byId(_journalId ?? '')?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daybook'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Journals',
            onPressed: () => context.push<void>(const JournalsPage()),
            icon: const Icon(Icons.library_books_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const DaybookSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'write',
        tooltip: 'Write an entry',
        onPressed: () =>
            context.push<void>(EntryEditorPage(journalId: journalId)),
        child: const Icon(Icons.edit_rounded),
      ),
      body: CollectionView<DiaryEntry>(
        builder: (context, items) {
          final entries = newestFirst(
            items.where((e) => journalId == null || e.journalId == journalId),
          );
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            itemCount: entries.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WeekStrip(entries: items),
                    const SizedBox(height: 16),
                    const WaitingCards(),
                    const PromptCard(),
                    const SizedBox(height: 18),
                    JournalPicker(
                      includeAll: true,
                      selected: journalId,
                      onSelected: (id) => setState(() => _journalId = id),
                    ),
                    if (entries.isEmpty)
                      const EmptyState(
                        icon: Icons.auto_stories_outlined,
                        title: 'Nothing here yet',
                        message: 'The first page can be a single sentence.',
                      ),
                  ],
                );
              }
              final entry = entries[i - 1];
              final startsMonth =
                  i == 1 || !_sameMonth(entry.date, entries[i - 2].date);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (startsMonth)
                    Padding(
                      padding: const EdgeInsets.only(top: 22, bottom: 2),
                      child: Text(
                        Fmt.pattern('MMMM y', entry.date),
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    )
                  else
                    const Divider(),
                  EntryTile(entry: entry),
                ],
              );
            },
          );
        },
      ),
    );
  }

  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;
}
