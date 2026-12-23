import 'package:flutter/services.dart';
import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../room_scope.dart';

/// Adds a quote or thought about [book], or changes [editing].
Future<void> showNoteSheet(
  BuildContext context, {
  required Book book,
  Note? editing,
}) async {
  final cubit = context.read<CollectionCubit<Note>>();
  final page = context.readRoom().pageOf(book.id);
  final note = await context.sheet<Note>(
    (_) => _NoteForm(book: book, editing: editing, currentPage: page),
  );
  if (note == null) return;
  await (editing == null ? cubit.add(note) : cubit.update(note));
}

class _NoteForm extends StatefulWidget {
  const _NoteForm({
    required this.book,
    required this.editing,
    required this.currentPage,
  });

  final Book book;
  final Note? editing;
  final int currentPage;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.editing?.text);
  late final _page = TextEditingController(
    text: '${widget.editing?.page ?? widget.currentPage}',
  );
  late bool _isQuote = widget.editing?.isQuote ?? true;

  @override
  void dispose() {
    _text.dispose();
    _page.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      Note(
        id: widget.editing?.id ?? newId(),
        bookId: widget.book.id,
        text: _text.text.trim(),
        page: int.parse(_page.text),
        isQuote: _isQuote,
        createdAt: widget.editing?.createdAt ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.book.title, style: context.text.headlineSmall),
        const SizedBox(height: Gap.lg),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('Quote')),
            ButtonSegment(value: false, label: Text('Thought')),
          ],
          selected: {_isQuote},
          onSelectionChanged: (s) => setState(() => _isQuote = s.first),
        ),
        const SizedBox(height: Gap.md),
        TextFormField(
          controller: _text,
          minLines: 3,
          maxLines: 8,
          maxLength: 600,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: _isQuote
                ? 'Copy the sentence'
                : 'What crossed your mind?',
          ),
          validator: Validators.required,
        ),
        const SizedBox(height: Gap.sm),
        TextFormField(
          controller: _page,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Page'),
          validator: Validators.number(min: 0, max: widget.book.pages),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(onPressed: _save, child: const Text('Save note')),
      ],
    ),
  );
}
