import 'package:flutter/services.dart';
import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/entry_query.dart';
import '../../domain/mood_entry.dart';
import '../../domain/reflection.dart';
import '../widgets/entry_card.dart';
import '../widgets/mood_context.dart';
import '../widgets/reflection_card.dart';
import 'entry_filter_sheet.dart';
import 'reflection_page.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final _search = TextEditingController();
  EntryQuery _query = const EntryQuery();
  bool _showsReflections = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _filter() async {
    final next = await context.sheet<EntryQuery>(
      (_) => EntryFilterSheet(query: _query),
    );
    if (next != null) setState(() => _query = next);
  }

  Future<void> _export(List<MoodEntry> entries) async {
    final activities = context.read<CollectionCubit<Activity>>().items;
    await Clipboard.setData(
      ClipboardData(text: entriesToCsv(entries, activities)),
    );
    if (mounted) context.toast('${entries.length} entries copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.apply(context.entries);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        actions: [
          if (_showsReflections)
            IconButton(
              tooltip: 'Write a reflection',
              onPressed: () => context.push<void>(
                ReflectionPage(prompt: promptFor(DateTime.now())),
              ),
              icon: const Icon(Icons.edit_rounded),
            )
          else
            IconButton(
              tooltip: 'Copy as CSV',
              onPressed: results.isEmpty ? null : () => _export(results),
              icon: const Icon(Icons.table_chart_outlined),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Check-ins')),
                  ButtonSegment(value: true, label: Text('Reflections')),
                ],
                selected: {_showsReflections},
                onSelectionChanged: (value) =>
                    setState(() => _showsReflections = value.first),
              ),
            ),
          ),
          if (_showsReflections)
            const Expanded(child: _Reflections())
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _search,
                      hint: 'Notes or words',
                      onChanged: (text) =>
                          setState(() => _query = _query.withText(text)),
                    ),
                  ),
                  Badge.count(
                    count: _query.filterCount,
                    isLabelVisible: _query.filterCount > 0,
                    child: IconButton.outlined(
                      tooltip: 'Filter',
                      constraints: const BoxConstraints.tightFor(
                        width: 50,
                        height: 50,
                      ),
                      onPressed: _filter,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _entries(results)),
          ],
        ],
      ),
    );
  }

  Widget _entries(List<MoodEntry> results) => CollectionView<MoodEntry>(
    empty: const EmptyState(
      icon: Icons.menu_book_rounded,
      title: 'Your story starts here',
      message: 'Check in from Today and it appears in the journal.',
    ),
    builder: (context, _) => results.isEmpty
        ? EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No entries match',
            message: 'Try another word or fewer filters.',
            actionLabel: 'Clear filters',
            onAction: () => setState(() {
              _search.clear();
              _query = const EntryQuery();
            }),
          )
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            itemCount: results.length,
            itemBuilder: (context, i) {
              final entry = results[i];
              final isNewMonth =
                  i == 0 ||
                  results[i - 1].at.month != entry.at.month ||
                  results[i - 1].at.year != entry.at.year;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isNewMonth)
                    SectionHeader(
                      Fmt.pattern('MMMM y', entry.at),
                      padding: const EdgeInsets.only(top: 6, bottom: 12),
                    ),
                  EntryCard(entry: entry),
                ],
              );
            },
          ),
  );
}

class _Reflections extends StatelessWidget {
  const _Reflections();

  @override
  Widget build(BuildContext context) => CollectionView<Reflection>(
    empty: const EmptyState(
      icon: Icons.auto_stories_rounded,
      title: 'No reflections yet',
      message: 'Answer the question on Today, or start with the pencil.',
    ),
    builder: (context, all) {
      final sorted = [...all]..sort((a, b) => b.at.compareTo(a.at));
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        itemCount: sorted.length,
        itemBuilder: (_, i) => ReflectionCard(reflection: sorted[i]),
      );
    },
  );
}
