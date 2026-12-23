import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';

/// Pops with the title of the chosen note, or a new title typed by the user.
class LinkPicker extends StatefulWidget {
  const LinkPicker({super.key, required this.excludeId});

  final String excludeId;

  @override
  State<LinkPicker> createState() => _LinkPickerState();
}

class _LinkPickerState extends State<LinkPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final text = _query.trim();
    final titles = {
      for (final note in context.watch<CollectionCubit<Note>>().state.items)
        if (note.id != widget.excludeId &&
            note.status != NoteStatus.trashed &&
            note.title.trim().isNotEmpty &&
            note.title.toLowerCase().contains(text.toLowerCase()))
          note.title.trim(),
    }.take(8).toList();
    final isNew =
        text.isNotEmpty &&
        !text.contains(RegExp(r'[\[\]]')) &&
        !titles.any((t) => t.toLowerCase() == text.toLowerCase());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Link a note', style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        SearchField(
          hint: 'Find or name a note',
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: Gap.sm),
        for (final title in titles)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.sticky_note_2_outlined),
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => context.pop(title),
          ),
        if (isNew)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.note_add_outlined),
            title: Text('Link to new note "$text"'),
            onTap: () => context.pop(text),
          ),
      ],
    );
  }
}
