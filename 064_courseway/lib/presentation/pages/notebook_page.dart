import 'package:courseway/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/course.dart';
import '../../domain/note.dart';
import '../learn_context.dart';
import '../widgets/inbox_button.dart';
import '../widgets/note_card.dart';

/// All notes with search, a course filter and Markdown export.
class NotebookPage extends StatefulWidget {
  const NotebookPage({super.key});

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  final _search = TextEditingController();
  String? _courseId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _export(List<Note> notes) async {
    final text = notesToMarkdown(notes, context.readAll<Course>());
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('${notes.length} notes copied as Markdown');
  }

  void _clear() {
    _search.clear();
    setState(() => _courseId = null);
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watchAll<Note>();
    final found = findNotes(all, text: _search.text, courseId: _courseId);
    final courseIds = {for (final n in all) n.courseId};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notebook'),
        actions: [
          IconButton(
            tooltip: 'Copy as Markdown',
            onPressed: found.isEmpty ? null : () => _export(found),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const InboxButton(),
        ],
      ),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.edit_note_rounded,
              title: 'Your notebook is empty',
              message:
                  'Hold any paragraph in a lesson to quote it, or tap the '
                  'note button.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                SearchField(
                  controller: _search,
                  hint: 'Search ${all.length} notes',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                ChoiceChips<String?>(
                  values: [null, ...courseIds],
                  selected: _courseId,
                  labelOf: (id) =>
                      id == null ? 'All' : context.course(id)?.title ?? 'Other',
                  onSelected: (id) => setState(() => _courseId = id),
                ),
                const SizedBox(height: 16),
                if (found.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching notes',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  ),
                for (final note in found) NoteCard(note: note),
              ],
            ),
    );
  }
}
