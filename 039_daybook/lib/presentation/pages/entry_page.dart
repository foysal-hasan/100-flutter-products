import 'package:daybook/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/diary_entry.dart';
import '../../domain/diary_search.dart';
import '../diary_context.dart';
import '../widgets/story_view.dart';
import 'entry_editor_page.dart';
import 'prompt_page.dart';
import 'search_page.dart';

class EntryPage extends StatelessWidget {
  const EntryPage({super.key, required this.entryId});

  final String entryId;

  void _delete(BuildContext context, DiaryEntry entry) {
    final cubit = context.read<CollectionCubit<DiaryEntry>>()..remove(entry.id);
    context
      ..undoable('Entry deleted', () => cubit.add(entry))
      ..pop<void>();
  }

  Future<void> _copy(BuildContext context, DiaryEntry entry) async {
    await Clipboard.setData(ClipboardData(text: toMarkdown([entry], longDate)));
    if (context.mounted) context.toast('Entry copied');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<DiaryEntry>>();
    final entry = cubit.byId(entryId);
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.auto_stories_outlined,
          title: 'This page is gone',
        ),
      );
    }
    final journal = context.watchJournal(entry.journalId);
    final ordered = newestFirst(cubit.items);
    final index = ordered.indexWhere((e) => e.id == entryId);
    final newer = index > 0 ? ordered[index - 1] : null;
    final older = ordered.elementAtOrNull(index + 1);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: entry.favourite ? 'Remove bookmark' : 'Bookmark',
            onPressed: () =>
                cubit.update(entry.copyWith(favourite: !entry.favourite)),
            icon: Icon(
              entry.favourite
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: entry.favourite ? context.colors.primary : null,
            ),
          ),
          IconButton(
            tooltip: 'Edit entry',
            onPressed: () => context.push<void>(EntryEditorPage(entry: entry)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More actions',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => _copy(context, entry),
                child: const Text('Copy text'),
              ),
              PopupMenuItem(
                value: () => _delete(context, entry),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: [
          Text(
            longDate(entry.date),
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(entry.title, style: context.text.displaySmall),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (entry.mood case final mood?)
                Pill(
                  mood.label,
                  icon: moodIcons[mood],
                  color: moodColors[mood],
                ),
              if (journal != null)
                Pill(journal.name, color: Color(journal.color)),
              if (entry.place.isNotEmpty)
                Pill(
                  entry.place,
                  icon: Icons.place_outlined,
                  color: context.colors.onSurfaceVariant,
                ),
            ],
          ),
          if (entry.prompt.isNotEmpty) ...[
            const SizedBox(height: 18),
            InkWell(
              onTap: () => context.push<void>(PromptPage(prompt: entry.prompt)),
              child: Text(
                entry.prompt,
                style: context.text.titleMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: context.colors.primary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          StoryView(entry.body),
          if (entry.tags.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final tag in entry.tags)
                  ActionChip(
                    label: Text('#$tag'),
                    onPressed: () => context.push<void>(
                      SearchPage(initial: DiaryQuery(tags: {tag})),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          Text(
            countLabel(entry.wordCount, 'word'),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const Divider(height: 40),
          Row(
            children: [
              Expanded(
                child: _Neighbour(entry: older, label: 'Earlier', start: true),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _Neighbour(entry: newer, label: 'Later', start: false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Neighbour extends StatelessWidget {
  const _Neighbour({
    required this.entry,
    required this.label,
    required this.start,
  });

  final DiaryEntry? entry;
  final String label;
  final bool start;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    if (entry == null) return const SizedBox();
    return InkWell(
      onTap: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => EntryPage(entryId: entry.id)),
      ),
      child: Column(
        crossAxisAlignment: start
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          Text(
            '$label · ${Fmt.dayMonth(entry.date)}',
            style: context.text.labelMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
          Text(
            entry.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: start ? TextAlign.start : TextAlign.end,
            style: context.text.titleSmall,
          ),
        ],
      ),
    );
  }
}
