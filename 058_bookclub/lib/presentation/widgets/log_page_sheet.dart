import 'package:flutter/services.dart';
import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/progress.dart';
import '../room_actions.dart';
import '../room_scope.dart';

/// Asks for the page the reader stopped on. With [minutes] the sitting counts
/// towards the reading speed. Returns true when something was logged.
Future<bool> showLogPageSheet(
  BuildContext context,
  Book book, {
  int minutes = 0,
}) async {
  final page = await context.sheet<int>(
    (_) => _LogPageForm(
      book: book,
      entry:
          context.readRoom().entry(book.id) ??
          ShelfEntry(
            bookId: book.id,
            status: ShelfStatus.want,
            addedAt: DateTime.now(),
          ),
      minutes: minutes,
    ),
  );
  if (page == null || !context.mounted) return false;
  context.logReading(book, page, minutes: minutes);
  return true;
}

class _LogPageForm extends StatefulWidget {
  const _LogPageForm({
    required this.book,
    required this.entry,
    required this.minutes,
  });

  final Book book;
  final ShelfEntry entry;
  final int minutes;

  @override
  State<_LogPageForm> createState() => _LogPageFormState();
}

class _LogPageFormState extends State<_LogPageForm> {
  final _form = GlobalKey<FormState>();
  final _page = TextEditingController();

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) context.pop(int.parse(_page.text));
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Where did you stop?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.xs),
        Text(
          widget.minutes > 0
              ? '${widget.minutes} minutes with ${widget.book.title}'
              : 'You were on page ${widget.entry.page} of ${widget.book.pages}',
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _page,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: context.text.headlineSmall,
          decoration: const InputDecoration(labelText: 'Page'),
          validator: (v) =>
              pageProblem(int.tryParse(v ?? ''), widget.entry, widget.book),
          onFieldSubmitted: (_) => _submit(),
        ),
        TextButton(
          onPressed: () => context.pop(widget.book.pages),
          child: const Text('I finished the book'),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    ),
  );
}
