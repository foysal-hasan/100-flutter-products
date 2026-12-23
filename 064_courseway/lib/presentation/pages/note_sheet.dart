import 'package:courseway/core/core.dart';

import '../../domain/note.dart';
import '../learn_context.dart';

/// Creates or edits a note.
class NoteSheet extends StatefulWidget {
  const NoteSheet({
    super.key,
    required this.courseId,
    required this.lessonId,
    this.quote = '',
    this.note,
  });

  final String courseId;
  final String lessonId;
  final String quote;
  final Note? note;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final _text = TextEditingController(text: widget.note?.text);
  late bool _pinned = widget.note?.pinned ?? false;

  String get _quote => widget.note?.quote ?? widget.quote;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final notes = context.read<CollectionCubit<Note>>();
    final now = DateTime.now();
    final text = _text.text.trim();
    final note = widget.note;
    note == null
        ? notes.add(
            Note(
              id: newId(),
              courseId: widget.courseId,
              lessonId: widget.lessonId,
              text: text,
              quote: widget.quote,
              pinned: _pinned,
              updatedAt: now,
            ),
          )
        : notes.update(
            note.copyWith(text: text, pinned: _pinned, updatedAt: now),
          );
    context.pop<void>();
  }

  void _delete() {
    final note = widget.note!;
    final notes = context.read<CollectionCubit<Note>>()..remove(note.id);
    showUndo(context, 'Note deleted', () => notes.add(note));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              widget.note == null ? 'New note' : 'Edit note',
              style: context.text.titleLarge,
            ),
          ),
          IconButton(
            tooltip: _pinned ? 'Unpin' : 'Pin',
            onPressed: () => setState(() => _pinned = !_pinned),
            icon: Icon(
              _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _pinned ? context.colors.tertiary : null,
            ),
          ),
          if (widget.note != null)
            IconButton(
              tooltip: 'Delete note',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      if (_quote.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
          _quote,
          style: context.text.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
      const SizedBox(height: 14),
      TextField(
        controller: _text,
        autofocus: widget.note == null,
        minLines: 4,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(hintText: 'In your own words'),
      ),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: _text.text.trim().isEmpty ? null : _save,
        child: const Text('Save note'),
      ),
    ],
  );
}
